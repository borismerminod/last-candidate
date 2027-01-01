# THE LAST CANDIDATE

Jeu Roblox : battle royale satirique sur le recrutement (16 joueurs, 4 manches
éliminatoires). Premier jeu Roblox de l'utilisateur. On échange **en français**.

## Organisation du dépôt

| Chemin                 | Contenu                                                              |
|------------------------|----------------------------------------------------------------------|
| `document/`            | Toute la documentation du projet (fichiers `.md`)                    |
| `maquette/`            | Maquettes HTML des 4 manches                                         |
| `places/`              | Instantanés de scènes enregistrés depuis Studio (`.rbxl` / `.rbxlx`) |
| `src/server/`          | Scripts serveur → `ServerScriptService > Server`                     |
| `src/client/`          | Scripts joueur → `StarterPlayer > StarterPlayerScripts > Client`     |
| `src/shared/`          | Modules partagés → `ReplicatedStorage > Shared`                      |
| `default.project.json` | Plan de synchro Rojo                                                 |
| `rokit.toml`           | Outils installés avec Rokit : Rojo 7.7.1, selene, luau-lsp           |
| `selene.toml`          | Configuration du linter selene (`std = "roblox"`)                    |
| `outils/verifier.py`   | Vérifie `src/` avec selene + luau-lsp (`python3 outils/verifier.py`) |

### Documents (`document/`)
- `GAME_CONCEPT.md` : concept de référence. À lire avant de concevoir ou coder
  une manche. Ne pas trancher ses « points à préciser » sans demander.
- `ROBLOX_FAQ.md` : guide Roblox rangé par thème. **Chaque réponse à une
  question Roblox de l'utilisateur y est consignée** : l'intégrer dans la bonne
  partie, corriger ce qui devient faux, ajouter une ligne dans l'annexe
  « questions posées ».
- `ROBLOX_LINUX.md` : Studio sous Linux (Vinegar en Flatpak), dépannage.
- `COMFYUI_FAQ.md` : ComfyUI (images, 3D, sons par IA, en local sur une AMD
  RX 6600 de 8 Go). Même règle que la FAQ Roblox : chaque réponse à une
  question ComfyUI y est consignée, rangée par thème, avec une ligne dans
  l'annexe. Ce qui touche l'import dans Roblox reste dans `ROBLOX_FAQ.md`.
- `3C.md` : formalisation des 3C (Caméra, Contrôles, Character) de **toutes
  les manches**, dans un seul document, complété au fur et à mesure. Structure
  tirée de `GDD_Model.odt` (modèle à ne pas modifier). Décisions numérotées
  `M<manche>-<C|K|P><n°>`, consignées dans le journal en fin de document.

Tout nouveau document `.md` va dans `document/`, pas à la racine (sauf ce
`CLAUDE.md` et le `README.md`).

## Façon de travailler

- **L'utilisateur apprend Roblox et Luau** : expliquer, guider pas à pas, relire
  son code. **Ne pas écrire les scripts du jeu à sa place** (sauf demande
  explicite). Il lance lui-même les commandes.
- **Code** : uniquement dans `src/`, en Luau. Rojo le synchronise **dans un
  seul sens** (PC → Studio). Ne jamais demander à l'utilisateur de modifier un
  script dans Studio.
- **Scène** (map, décor, éclairage) : construite dans Studio, sauvegardée dans
  le cloud Roblox, instantanés dans `places/`. Rojo ne doit pas la gérer.
- Extensions : `.server.luau` = Script, `.client.luau` = LocalScript,
  `.luau` = ModuleScript.
- Studio tourne sous Wine/Flatpak : il n'a accès qu'à ce dossier
  (`flatpak override --filesystem=~/last-candidate`), visible en `Z:\` dans
  ses fenêtres de fichiers.

## Git

- `main` = version stable. Un chantier = une branche `feature/<sujet>`,
  fusionnée dans `main` une fois testée.
- Branche en cours : `feature/3C` (formalisation des 3C de toutes les
  manches, dans `document/3C.md`).
- Messages de commit en français.

## À faire

- Nettoyer `default.project.json` : retirer `Workspace` (Baseplate),
  `Lighting` et `SoundService` générés par `rojo init`, pour ne garder que
  `ReplicatedStorage`, `ServerScriptService` et `StarterPlayer`.
