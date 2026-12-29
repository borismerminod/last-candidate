---
name: commenter-code
description: À lire quand l'utilisateur demande d'ajouter des commentaires dans du code existant. Décrit le style de commentaires attendu : une liste claire de points pour chaque fonction, sans commenter les variables globales ni les attributs de classe.
user-invocable: true
---

# Commenter le code

Ce skill décrit comment ajouter des commentaires dans le code de ce projet. Il s'applique uniquement quand l'utilisateur demande explicitement de commenter du code (l'agent ne commente jamais le code de sa propre initiative, voir `.agent/AGENT.md`).

## Ce qui est commenté

- **Une fonction** : ajouter au-dessus de sa définition un commentaire d'en-tête en forme de **liste de points clairs et lisibles** qui explique brièvement ce que fait la fonction.
- **Rien d'autre par défaut** : ne pas commenter les variables locales globales au niveau du module, les attributs de classe, les tables de configuration (`DEFAUTS`, etc.) ni les valeurs individuelles.

## Format du commentaire d'une fonction

- Une ligne par point, chacune commençant par `--`.
- Points courts : une idée par point, pas de phrases longues.
- Décrire le **rôle**, les **paramètres attendus** et les **effets notables** (effets de bord, valeurs de retour) — pas de simple reformulation du code.
- En français.
- Indentation identique à celle de la définition de la fonction.

Exemple :

```luau
-- Charge la configuration de la manche et recherche l'objet Manche correspondant.
-- Retourne nil si la configuration est introuvable.
-- N'applique aucun effet de bord sur les objets du jeu.
function MonModule.chargerConfiguration(nomConfiguration)
	...
end
```

## Règles

- **Ne jamais modifier la logique du code** en commentant : seuls des commentaires sont ajoutés.
- **Tout en français.**
- Respecte les autres règles de `.agent/AGENT.md` (notamment `rbx_check` si le fichier touche à Roblox/Luau).
- Réponse courte : chemin(s) du(des) fichier(s) modifié(s), une ou deux phrases.