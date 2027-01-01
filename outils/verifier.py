#!/usr/bin/env python3
"""Vérifie le code Luau du projet avec selene (linter) et luau-lsp (types).

Usage, depuis n'importe où :
    python3 outils/verifier.py                      # tout src/
    python3 outils/verifier.py src/client/X.luau    # un fichier ou un dossier

Régénère sourcemap.json avant l'analyse, fusionne les résultats des deux outils
et affiche un résumé court : ✓ ou ✗ suivi des erreurs et avertissements.
Code de sortie : 0 sans erreur, 1 avec des erreurs, 2 si un outil manque.
Voir document/ROBLOX_FAQ.md, partie 16.
"""
import os
import re
import subprocess
import sys

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFINITIONS = "globalTypes.d.luau"
URL_DEFINITIONS = "https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau"
MAX_LIGNES = 40

# selene --display-style=quiet : "src/a.luau:3:7: warning[unused_variable]: message"
RE_SELENE = re.compile(r"^(.+?):(\d+):(\d+): (error|warning)\[([\w-]+)\]: (.*)$")
# luau-lsp : "src/a.luau(3,7): LocalUnused: message", parfois "/chemin/a.luau [game/...](3,7): TypeError: ..."
RE_LUAU = re.compile(r"^(.+?)(?: \[[^\]]*\])?\((\d+),(\d+)\): (\w+): (.*)$")


def executer(commande):
    env = dict(os.environ)
    rokit = os.path.expanduser("~/.rokit/bin")
    env["PATH"] = rokit + os.pathsep + env.get("PATH", "")
    try:
        resultat = subprocess.run(commande, cwd=RACINE, env=env, capture_output=True, text=True, timeout=180)
    except FileNotFoundError:
        return None
    return resultat.stdout + resultat.stderr


def relatif(chemin):
    chemin = os.path.normpath(os.path.join(RACINE, chemin))
    return os.path.relpath(chemin, RACINE)


def analyser_selene(cibles):
    sortie = executer(["selene", "--display-style=quiet", *cibles])
    if sortie is None:
        return None
    resultats = []
    for ligne in sortie.splitlines():
        m = RE_SELENE.match(ligne.strip())
        if m:
            fichier, lig, col, niveau, regle, message = m.groups()
            gravite = "erreur" if niveau == "error" else "avertissement"
            resultats.append((relatif(fichier), int(lig), int(col), gravite, f"selene {regle}", message))
    return resultats


def analyser_luau_lsp(cibles):
    commande = [
        "luau-lsp", "analyze", "--platform=roblox",
        f"--definitions:@roblox={DEFINITIONS}", "--sourcemap=sourcemap.json", *cibles,
    ]
    sortie = executer(commande)
    if sortie is None:
        return None
    resultats = []
    for ligne in sortie.splitlines():
        if ligne.startswith("["):  # [INFO] / [WARN] du programme lui-même
            continue
        m = RE_LUAU.match(ligne.strip())
        if m:
            fichier, lig, col, genre, message = m.groups()
            gravite = "erreur" if genre.endswith("Error") else "avertissement"
            resultats.append((relatif(fichier), int(lig), int(col), gravite, f"luau-lsp {genre}", message))
        elif resultats and ligne.strip() and not ligne.startswith("WARNING"):
            # Suite d'un message d'erreur sur plusieurs lignes : on la rattache au précédent
            precedent = resultats[-1]
            resultats[-1] = precedent[:5] + (f"{precedent[5]} {ligne.strip()}",)
    return resultats


def fusionner(listes):
    """Un même problème (fichier, ligne, gravité) signalé par les deux outils n'apparaît qu'une fois."""
    vus = {}
    for resultat in (r for liste in listes for r in liste):
        cle = (resultat[0], resultat[1], resultat[3])
        if cle in vus:
            ancien = vus[cle]
            vus[cle] = ancien[:4] + (f"{ancien[4]} + {resultat[4]}",) + ancien[5:]
        else:
            vus[cle] = resultat
    return sorted(vus.values(), key=lambda r: (r[3] != "erreur", r[0], r[1], r[2]))


def main():
    cibles = []
    for argument in sys.argv[1:] or ["src"]:
        chemin = os.path.abspath(os.path.expanduser(argument))
        if not os.path.exists(chemin):  # chemin relatif à la racine du projet
            chemin = os.path.join(RACINE, os.path.expanduser(argument))
        if not os.path.exists(chemin):
            print(f"✗ Chemin introuvable : {argument} (donner un chemin absolu ou relatif à {RACINE})")
            return 2
        cibles.append(os.path.relpath(chemin, RACINE))

    if not os.path.isfile(os.path.join(RACINE, DEFINITIONS)):
        print(f"✗ {DEFINITIONS} manquant. Le télécharger depuis la racine du projet :")
        print(f"  curl -L -o {DEFINITIONS} {URL_DEFINITIONS}")
        return 2

    sortie_rojo = executer(["rojo", "sourcemap", "default.project.json", "--output", "sourcemap.json"])
    if sortie_rojo is None or "Created sourcemap" not in sortie_rojo:
        print("⚠ sourcemap.json n'a pas pu être régénéré : les require peuvent être mal résolus.")

    selene = analyser_selene(cibles)
    luau = analyser_luau_lsp(cibles)
    manquants = [nom for nom, r in (("selene", selene), ("luau-lsp", luau)) if r is None]
    if manquants:
        print(f"✗ Outil introuvable : {', '.join(manquants)} (installer avec rokit add, voir ROBLOX_FAQ.md partie 16)")
        return 2

    # luau-lsp signale aussi les modules chargés par les fichiers vérifiés : on ne garde que les cibles
    tous = fusionner([luau, selene])
    resultats = [r for r in tous if any(r[0] == c or r[0].startswith(c.rstrip("/") + "/") for c in cibles)]
    ailleurs = len(tous) - len(resultats)
    erreurs = sum(1 for r in resultats if r[3] == "erreur")
    avertissements = len(resultats) - erreurs

    note = f" ({ailleurs} autre(s) dans des fichiers non demandés, ignoré(s))" if ailleurs else ""
    if not resultats:
        print(f"✓ Aucune erreur ni avertissement (selene + luau-lsp).{note}")
        return 0
    symbole = "✗" if erreurs else "✓"
    print(f"{symbole} {erreurs} erreur(s), {avertissements} avertissement(s) (selene + luau-lsp){note}")
    for fichier, lig, col, gravite, source, message in resultats[:MAX_LIGNES]:
        print(f"- {gravite} {fichier}:{lig}:{col} [{source}] {message}")
    if len(resultats) > MAX_LIGNES:
        print(f"… et {len(resultats) - MAX_LIGNES} de plus : vérifier un fichier à la fois.")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.exit(main())
