# Roblox — Guide du projet

Notes rassemblées pendant le développement de **THE LAST CANDIDATE** (premier
jeu Roblox), rangées par thème. L'installation de Studio sous Linux est dans
`ROBLOX_LINUX.md`.

---

## L'essentiel en 1 minute

```
  TON PC (last-candidate/)        ROBLOX STUDIO              CLOUD ROBLOX
  ┌──────────────────────┐        ┌──────────────┐           ┌──────────────┐
  │ src/   → le code     │  Rojo  │ code         │  Save /   │ le jeu       │
  │ places/→ instantanés │ ─────► │ + map        │  Publish  │ + historique │
  │ Git    → historique  │ (sens  │              │ ────────► │   des        │
  │          du code     │ unique)│              │ ◄──────── │   versions   │
  └──────────────────────┘        └──────────────┘  ouvrir   └──────────────┘
```

| Quoi                              | Où on le modifie        | Où il est sauvegardé                         |
|-----------------------------------|-------------------------|----------------------------------------------|
| **Code** (scripts)                | Fichiers `src/` sur le PC | Git (+ copie dans le cloud quand on publie)  |
| **Scène** (map, décor, lumières)  | Studio, à la souris     | Cloud Roblox (+ instantanés dans `places/`)  |

### Les 3 règles d'or
1. **Le code se modifie uniquement dans `src/`**, jamais dans Studio : Rojo
   écraserait la modification.
2. **La scène se modifie uniquement dans Studio** : Rojo n'y touche pas.
3. **`git status` avant chaque `git add -A`**, pour savoir ce qu'on enregistre.

---

## 1. Où vit le jeu ?

**Dans le cloud Roblox.** Un jeu est une **experience** qui contient une ou
plusieurs **places** (niveaux), stockées sur les serveurs Roblox et liées au
compte. On les rouvre depuis n'importe quel PC qui a Studio.

| Action dans Studio      | Effet                                                        |
|-------------------------|--------------------------------------------------------------|
| *Save to Roblox*        | Enregistre dans le cloud, **pas visible** des joueurs        |
| *Publish to Roblox*     | Enregistre **et** met à jour la version jouée en ligne       |
| *Save to File*          | Copie locale : `.rbxl` (binaire) ou `.rbxlx` (texte XML)     |

- Chaque *Save*/*Publish* crée une version dans l'**historique Roblox**
  (Studio → *Game Settings* → *Version History*, ou create.roblox.com).
- Les joueurs jouent toujours à la version **publiée**.
- **Team Create** (travailler à plusieurs en même temps) ne marche qu'en cloud.
- Studio fait aussi des auto-sauvegardes locales en cas de plantage.

---

## 2. Rojo : le pont entre le PC et Studio

### Ce qu'il fait
Rojo copie les fichiers de `src/` dans Studio, **en direct et dans un seul
sens** : `PC ──► Studio`. Il ne renvoie **jamais** rien de Studio vers le PC.

> Exemple : les fichiers `Hello`, `init.server.luau`, `init.client.luau` ont
> été créés sur le PC par `rojo init`. Au *Connect*, Rojo les a **envoyés**
> dans Studio. Ce n'est pas Studio qui les a envoyés vers le PC.

### Où arrive chaque fichier
| Dossier sur le PC | Dans Studio                                     |
|-------------------|-------------------------------------------------|
| `src/server/`     | `ServerScriptService > Server`                  |
| `src/client/`     | `StarterPlayer > StarterPlayerScripts > Client` |
| `src/shared/`     | `ReplicatedStorage > Shared`                    |

Cette correspondance est décrite dans `default.project.json`.

> **Fichiers `init`** : si un dossier contient `init.client.luau` (ou
> `init.server.luau`), Rojo transforme **le dossier lui-même** en script, et
> les autres fichiers du dossier deviennent ses **enfants**. C'est le cas des
> fichiers d'exemple de `rojo init`. Pour que `src/client/` reste un simple
> dossier de scripts, supprimer ou renommer `init.client.luau` (idem côté
> serveur).

### L'extension du fichier donne le type de script
| Type dans Studio | Où il tourne         | Extension       | Exemple                          |
|------------------|----------------------|-----------------|----------------------------------|
| `Script`         | Serveur              | `.server.luau`  | `src/server/Manche1.server.luau` |
| `LocalScript`    | Chez le joueur       | `.client.luau`  | `src/client/Camera.client.luau`  |
| `ModuleScript`   | Appelé par d'autres  | `.luau`         | `src/shared/Config.luau`         |

### Vérifier soi-même (Rojo lancé, Studio connecté)
1. Modifier `src/server/init.server.luau` → le script change aussitôt dans Studio ✅
2. Modifier ce script dans Studio → le fichier du PC ne bouge pas ❌
3. Ajouter une Part dans `Workspace` → aucun fichier n'apparaît sur le PC ❌

### ⚠️ Les pièges
- **Script modifié dans Studio** → écrasé à la prochaine modification du fichier.
- **Script créé dans Studio à l'intérieur de `Server`, `Client` ou `Shared`** →
  ces dossiers sont le reflet exact de `src/`, donc Rojo peut le **supprimer**
  à la prochaine synchro. Le copier sur le PC avant (voir partie 3).
- **`default.project.json` généré par `rojo init`** → il contient aussi une
  *Baseplate* (`Workspace`) et des réglages `Lighting` / `SoundService`, que Rojo
  réimpose à chaque synchro. Comme la scène se gère dans Studio, on retire ces
  sections pour ne garder que `ReplicatedStorage`, `ServerScriptService` et
  `StarterPlayer`. **(À faire)**

---

## 3. Ramener quelque chose de Studio vers le PC

Possible, mais **toujours à la main**.

### Un ou deux scripts : copier-coller
1. Studio : ouvrir le script → `Ctrl+A`, `Ctrl+C`.
2. Créer le fichier dans `src/` avec la bonne extension (tableau partie 2).
3. Coller, enregistrer → Rojo le renvoie dans Studio.
4. Supprimer l'original dans Studio s'il était **hors** des dossiers Rojo
   (sinon doublon).

### Beaucoup de choses : `rojo syncback`
Convertit un fichier de place en fichiers du projet :
1. Studio → *File → Save to File As…* → `places/travail.rbxlx`
   (sous Linux, Studio doit avoir accès au dossier du projet : voir
   `ROBLOX_LINUX.md`, partie Dépannage)
2. Simulation (n'écrit rien, liste ce qui changerait) :
   ```bash
   rojo syncback --input places/travail.rbxlx --dry-run --list
   ```
3. Si la liste convient :
   ```bash
   rojo syncback --input places/travail.rbxlx
   ```
4. `git status` pour voir ce qui a été écrit.

Syncback ne traite **que les endroits déclarés dans `default.project.json`**.
Ce n'est pas une synchro en direct : on la lance quand on en a besoin.

**Conseil** : Studio sert à tester une idée vite fait. Dès qu'un script est
gardé, il va dans `src/` et ne se modifie plus que là.

---

## 4. Git

### Pourquoi pas tout le jeu dans Git ?
Git suit des **fichiers texte** ligne par ligne. Un jeu Roblox enregistré est
**un seul gros fichier** :
- `.rbxl` (binaire) → Git le stocke, mais ne montre pas les différences.
- `.rbxlx` (XML) → du texte, mais illisible : déplacer un bloc change des
  dizaines de lignes.

D'où l'organisation : **code découpé en fichiers par Rojo → Git**, **scène →
cloud Roblox**.

### Ce qui va dans Git
| Fichier / dossier       | Dans Git ? | Rôle                                         |
|-------------------------|------------|----------------------------------------------|
| `src/`                  | ✅         | Le code                                      |
| `default.project.json`  | ✅         | Plan de synchro Rojo                         |
| `rokit.toml`            | ✅         | Version de Rojo du projet (7.7.1)            |
| `places/*.rbxlx`        | ✅         | Instantanés de scènes (voir ci-dessous)      |
| `*.rbxl.lock`, `*.rbxlx.lock`, `sourcemap.json` | ❌ | Fichiers temporaires (dans `.gitignore`) |

### Historiser les scènes
| Méthode                     | Comment                                                    | Limite                                                     |
|-----------------------------|------------------------------------------------------------|------------------------------------------------------------|
| **Historique Roblox**       | Automatique à chaque *Save*/*Publish*                      | Pas de branches, pas de lien avec les commits              |
| **Instantané dans Git**     | *Save to File As…* → `places/manche1.rbxlx`, puis commit   | Sert à **restaurer**, pas à voir ce qui a changé           |
| **`rojo syncback`**         | Convertit des parties de la scène en fichiers (partie 3)   | À la main, et la scène passe alors sous le contrôle de Rojo|

**Choix du projet** : historique Roblox en continu, plus un instantané
`places/` à chaque étape importante (arène terminée, avant une grosse
modification, avant une fusion dans `main`). Si ces fichiers deviennent gros
(plusieurs dizaines de Mo), passer à **Git LFS**.

### Branches
- **`main`** : version stable, qui fonctionne.
- **`feature/<sujet>`** : un chantier, fusionné dans `main` une fois testé.
  Branche en cours : `feature/manche1-3c`.

### Commandes utiles
```bash
git status                      # ce qui a changé
git add -A                      # tout préparer (nouveaux, modifiés, supprimés)
git commit -m "Message"         # enregistrer une étape
git log --oneline               # historique
git branch                      # branches (* = actuelle)
git switch main                 # changer de branche
git switch -c feature/xxx       # créer une branche et y aller
git switch main && git merge feature/xxx   # fusionner un chantier fini
```
Lire `git status` : `M` modifié · `D` supprimé ou déplacé · `??` nouveau,
pas encore suivi.

### Mettre le dépôt en ligne (GitHub / GitLab)
Créer le dépôt sur le site en **privé** et **vide** (sans README, sans
`.gitignore`, sans licence), sinon le premier envoi est refusé car les deux
historiques ne se connaissent pas.

1. **Enregistrer le travail en cours** avant d'envoyer. Ce qui concerne tout
   le projet (organisation, Rojo) va plutôt sur `main`, puis on le récupère
   dans la branche de travail :
   ```bash
   git switch main
   git add -A
   git commit -m "Organisation du projet et ajout de Rojo"
   git switch feature/manche1-3c
   git merge main
   ```
   (Les fichiers non enregistrés suivent quand on change de branche : c'est
   pour ça qu'on peut les enregistrer sur `main`.)
2. **Relier** le dépôt local au dépôt en ligne (l'URL HTTPS est affichée sur la
   page du dépôt, bouton *Code*) :
   ```bash
   git remote add origin https://github.com/<compte>/<depot>.git
   git remote -v
   ```
   `origin` est le nom habituel du dépôt en ligne.
3. **Envoyer** les deux branches :
   ```bash
   git push -u origin main
   git push -u origin feature/manche1-3c
   ```
   `-u` mémorise le lien : ensuite un simple `git push` suffit.

**Connexion** : ce PC utilise *Git Credential Manager* (`credential.helper =
manager`). Au premier `push`, il ouvre une fenêtre ou le navigateur pour se
connecter au compte. Le mot de passe du compte ne marche pas directement dans
le terminal (GitHub l'interdit depuis 2021).

**Si le push est refusé** (`rejected`, `fetch first`) : le dépôt en ligne
n'était pas vide. Récupérer son contenu puis renvoyer :
```bash
git pull origin main --allow-unrelated-histories
```

---

## 5. Routine de travail

1. Ouvrir la place dans Studio (depuis le cloud).
2. Terminal, dans `last-candidate/` : `rojo serve`
3. Studio : **Plugins → Rojo → Connect**
4. Coder dans `src/`, tester dans Studio (*Play*, ou *Test → Clients and
   Servers* pour simuler plusieurs joueurs).
5. Code OK → `git status` → `git add -A` → `git commit -m "..."`
6. Scène modifiée → *Save to Roblox* (et instantané `places/` si étape importante).
7. Prêt pour les joueurs → *Publish to Roblox*.
8. `Ctrl+C` dans le terminal pour arrêter Rojo.

**En cas de problème** : scène cassée → historique Roblox ou `places/` ;
code cassé → historique Git.

---

## 6. Installation (déjà faite, pour référence)

### Rokit puis Rojo
```bash
curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
```
Fermer et rouvrir le terminal, puis dans le projet :
```bash
rokit init
rokit add rojo-rbx/rojo
rojo init
```

### Plugin Rojo dans Studio (Linux / Vinegar)
`rojo plugin install` ne trouve pas Studio sous Vinegar, et la Toolbox est
pleine de faux plugins. On dépose le fichier à la main, **Studio fermé** :
```bash
mkdir -p ~/.var/app/org.vinegarhq.Vinegar/data/vinegar/prefixes/studio/drive_c/users/$USER/AppData/Local/Roblox/Plugins
```
```bash
curl -L -o ~/.var/app/org.vinegarhq.Vinegar/data/vinegar/prefixes/studio/drive_c/users/$USER/AppData/Local/Roblox/Plugins/Rojo.rbxm https://github.com/rojo-rbx/rojo/releases/download/v7.7.1/Rojo.rbxm
```
Le plugin et `rojo` doivent avoir **la même version** (`rojo --version`). Si
on met Rojo à jour, changer `v7.7.1` dans l'URL et refaire le téléchargement.

### Identité Git pour ce projet uniquement (si besoin)
```bash
git config user.name "Ton Nom"
git config user.email "ton@email.com"
```

---

## 7. Notes : les 3C de la manche 1

3C = **Character, Camera, Controls**. Roblox fournit déjà un personnage
(*Humanoid*), une caméra à la 3e personne et les contrôles PC, mobile et
manette. Le travail consiste à **régler** ce qui existe plutôt qu'à tout recoder :
- **Character** : vitesse (`WalkSpeed`), saut (`JumpHeight`), apparence (avatar
  libre ou tenue de candidat imposée).
- **Camera** : zoom min/max, angle, caméra plus éloignée pour voir l'arène et
  les boutons.
- **Controls** : sprint ? double saut ? Compatible PC, mobile et manette.

---

## 8. Studio : naviguer dans la scène et raccourcis clavier

La liste complète (et modifiable) des raccourcis est dans Studio :
**File → Advanced → Customize Shortcuts**. En cas de doute, c'est la référence.

### Se déplacer dans la scène (caméra de Studio)
Cliquer d'abord dans la vue 3D pour qu'elle ait le focus.

| Action                         | Commande                                      |
|--------------------------------|-----------------------------------------------|
| Regarder autour                | **Clic droit maintenu** + bouger la souris    |
| Avancer / reculer              | `W` / `S`                                     |
| Aller à gauche / droite        | `A` / `D`                                     |
| Monter / descendre             | `E` / `Q`                                     |
| Se déplacer lentement (précis) | Maintenir `Shift` en se déplaçant             |
| Zoomer                         | Molette                                       |
| Glisser la vue (pan)           | **Clic molette maintenu** + bouger la souris  |
| **Centrer sur l'objet choisi** | `F` (le plus utile quand on est perdu)        |

Vitesse de la caméra : *File → Studio Settings → Studio → Camera*.
Rotation trop rapide au clic droit sous Linux : voir `ROBLOX_LINUX.md`,
partie Dépannage.

> Le clavier est en QWERTY pour Studio : sur un clavier AZERTY, les touches
> sont à la **même place physique**, donc `Z` `Q` `S` `D` pour avancer /
> gauche / reculer / droite, et `A` / `E` pour descendre / monter.
> (Si ce n'est pas le cas chez toi, c'est que Wine utilise les lettres :
> tester et noter ici.)

### Outils de manipulation
| Outil                        | Raccourci |
|------------------------------|-----------|
| Sélectionner                 | `Ctrl+1`  |
| Déplacer                     | `Ctrl+2`  |
| Redimensionner               | `Ctrl+3`  |
| Tourner                      | `Ctrl+4`  |
| Repère local ↔ monde         | `Ctrl+L`  |
| Tourner de 90° (axe vertical)| `Ctrl+R`  |
| Basculer de 90°              | `Ctrl+T`  |

Le pas de déplacement (en *studs*) et de rotation (en degrés) se règle dans
l'onglet **Model** (zone *Snap to Grid*).

### Édition
| Action                             | Raccourci                    |
|------------------------------------|------------------------------|
| Annuler / Rétablir                 | `Ctrl+Z` / `Ctrl+Y`          |
| Copier / Couper / Coller           | `Ctrl+C` / `Ctrl+X` / `Ctrl+V` |
| Dupliquer                          | `Ctrl+D`                     |
| Supprimer                          | `Suppr`                      |
| Grouper en Model / Dégrouper       | `Ctrl+G` / `Ctrl+U`          |
| Renommer (dans l'Explorer)         | `F2`                         |
| Sélection multiple                 | `Ctrl+clic` ou `Shift+clic`  |

### Tester le jeu
| Action                                         | Raccourci  |
|------------------------------------------------|------------|
| **Play** (on apparaît avec son personnage)     | `F5`       |
| **Run** (le jeu tourne, sans personnage)       | `F8`       |
| Arrêter le test                                | `Shift+F5` |

Pendant *Play*, on contrôle le personnage comme un joueur (`WASD`/`ZQSD`,
`Espace` pour sauter). Les modifications faites pendant un test sont
**perdues** à l'arrêt.

### Enregistrer
| Action                    | Raccourci  |
|---------------------------|------------|
| Enregistrer               | `Ctrl+S`   |
| Publier sur Roblox        | `Alt+P`    |

### Fenêtres indispensables (onglet **View**)
- **Explorer** : l'arborescence de tout le jeu (Workspace, ServerScriptService…).
- **Properties** : les réglages de l'objet sélectionné (taille, couleur,
  ancrage `Anchored`…).
- **Output** : les messages des scripts (`print`) et les erreurs. À garder
  ouverte en permanence.

### Linux / Wine
Si un raccourci avec `Alt` ou `Ctrl+Alt` ne fait rien, il est probablement
intercepté par le bureau Linux (GNOME/KDE). Le changer dans *Customize
Shortcuts* ou dans les réglages du bureau.

---

## 9. Client et serveur

Un jeu Roblox en ligne, c'est **un serveur** (chez Roblox) et **un client par
joueur** (son PC, téléphone ou console).

```
                  ┌──────────────────────────┐
                  │         SERVEUR          │  1 seul, fait autorité
                  │ scores, timer, manches,  │
                  │ éliminations, apparition │
                  │ des boutons              │
                  └───┬──────────┬───────────┘
          RemoteEvent │          │ RemoteEvent
                ┌─────┴───┐  ┌───┴─────┐
                │ CLIENT  │  │ CLIENT  │  …  1 par joueur (16 max)
                │ joueur 1│  │ joueur 2│
                │ caméra, │  │ caméra, │
                │ touches,│  │ touches,│
                │ écran   │  │ écran   │
                └─────────┘  └─────────┘
```

| | Serveur | Client |
|---|---|---|
| Combien ? | Un seul pour la partie | Un par joueur |
| Rôle | **Décide** : règles, scores, qui est éliminé | **Affiche** et **capte** : caméra, touches, interface |
| Type de script | `Script` → `.server.luau` | `LocalScript` → `.client.luau` |
| Dossier du projet | `src/server/` → `ServerScriptService` | `src/client/` → `StarterPlayerScripts` |
| Visible par l'autre ? | Les joueurs ne voient **jamais** le code serveur | Le serveur ne voit pas ce qui se passe sur l'écran du joueur |

`src/shared/` → `ReplicatedStorage` : visible des **deux** côtés (réglages,
fonctions communes).

### Règle de sécurité
**Le serveur ne fait jamais confiance au client.** Un tricheur peut modifier
son client. Le client dit « j'ai touché un bouton », le serveur vérifie que
c'est possible avant de donner les points.

### Ce qu'on voit dans Studio pendant un test
- *Play* (`F5`) simule le serveur **et** ton client dans la même fenêtre.
- Onglet **Test** : un bouton bascule la vue entre **Client** (ce que voit le
  joueur) et **Server** (ce qui existe vraiment sur le serveur). Pratique pour
  vérifier qu'un objet existe bien côté serveur.
- **Output** affiche les messages des deux côtés, avec leur origine. Avec les
  scripts d'exemple de `rojo init`, on doit voir :
  `Hello world, from server!` et `Hello world, from client!`
- *Test → Clients and Servers* : un serveur et **plusieurs** clients dans des
  fenêtres séparées, pour tester à plusieurs.

### Pour la manche 1
| Côté serveur                                   | Côté client                                 |
|------------------------------------------------|---------------------------------------------|
| Faire apparaître les boutons de candidature    | Caméra (3C)                                 |
| Vérifier qui touche un bouton, compter les points | Touches spéciales (sprint ?) (3C)        |
| Chrono, fin de manche, éliminations            | Afficher score, chrono, annonces            |
| Vitesse et saut du personnage (3C)             | Effets visuels et sons locaux               |

---

## 10. Premier script : une caméra aérienne qui suit le personnage

### Où l'écrire
La caméra, c'est ce que voit **un** joueur → côté **client** → un
`LocalScript` → un fichier `.client.luau` dans `src/client/`, par exemple
`src/client/CameraAerienne.client.luau` (voir la note sur les fichiers `init`,
partie 2).

### Les notions à connaître
| Notion | Ce que c'est |
|---|---|
| `workspace.CurrentCamera` | La caméra du joueur |
| `CameraType` | `Custom` (par défaut) : Roblox gère la caméra. `Scriptable` : **c'est ton script qui la place** |
| `Players.LocalPlayer` | Le joueur de ce client (n'existe que côté client) |
| `.Character` | Le modèle 3D du joueur (peut être absent avant l'apparition ou après la mort) |
| `HumanoidRootPart` | La pièce invisible au centre du personnage : sa position = celle du perso |
| `Vector3.new(x, y, z)` | Un point ou un décalage dans l'espace. `y` = vers le haut |
| `CFrame` | Position **et** orientation. `CFrame.lookAt(depuis, vers)` donne un CFrame placé en `depuis` qui regarde `vers` |
| `RunService:BindToRenderStep(nom, priorité, fonction)` | Appelle `fonction(dt)` **à chaque image**, juste avant l'affichage. `dt` = temps écoulé depuis l'image précédente |
| `Enum.RenderPriority.Camera.Value + 1` | Priorité : passer **juste après** la caméra de Roblox, pour avoir le dernier mot |

### Le raisonnement
À chaque image :
1. Trouver le personnage, puis sa `HumanoidRootPart`. Si elle n'existe pas
   encore : ne rien faire pour cette image.
2. Mettre la caméra en `Scriptable`.
3. Position de la caméra = position du personnage + un décalage
   `Vector3.new(0, HAUTEUR, RECUL)` (au-dessus et un peu en arrière).
4. Orienter la caméra pour qu'elle regarde le personnage avec `CFrame.lookAt`.

### Squelette à compléter
```lua
-- 1. Récupérer les services Players et RunService (game:GetService)
-- 2. Réglages : HAUTEUR et RECUL (en studs)
-- 3. Récupérer le joueur local et la caméra
-- 4. Fonction appelée à chaque image :
--      a. personnage → HumanoidRootPart (sinon : return)
--      b. CameraType = Scriptable
--      c. position caméra = position perso + décalage
--      d. camera.CFrame = CFrame.lookAt(position caméra, position perso)
-- 5. Brancher la fonction avec BindToRenderStep
```

### Pièges
- **`RECUL` ne doit pas valoir 0** : une caméra pile à la verticale qui
  regarde vers le bas n'a pas de « haut » défini, l'image peut tourner
  n'importe comment. Un petit recul donne aussi une vue plus lisible.
- **Sens des touches** : Roblox déplace le personnage par rapport à la
  caméra. Avec un recul vers `+Z`, la caméra regarde vers `-Z`, donc
  « avancer » = monter à l'écran. Si on change de côté, les touches suivent.
- Utiliser `FindFirstChild("HumanoidRootPart")` plutôt que
  `.HumanoidRootPart` : si la pièce n'existe pas encore, on obtient `nil`
  au lieu d'une erreur.

### Améliorations (une fois que ça marche)
- **Réglages** : `camera.FieldOfView` (angle de vue, en degrés) pour un effet
  plus ou moins zoomé.
- **Mouvement doux** : au lieu de coller exactement au personnage, avancer
  d'une fraction vers lui à chaque image avec `Vector3:Lerp(cible, alpha)`.
  `alpha = 1 - math.exp(-vitesse * dt)` donne la même douceur quel que soit
  le nombre d'images par seconde.
- **Réapparition** : avec le mouvement doux, la caméra glisse à travers la
  map quand le perso réapparaît ailleurs. Repérer le changement de
  `HumanoidRootPart` et se replacer d'un coup.

### Tester
`rojo serve` + Connect, puis `F5`. Les erreurs du script s'affichent en rouge
dans **Output**, avec le nom du fichier et la ligne.

### Documentation officielle
- Caméras : https://create.roblox.com/docs/workspace/cameras
- `Camera` : https://create.roblox.com/docs/reference/engine/classes/Camera
- `CFrame` : https://create.roblox.com/docs/reference/engine/datatypes/CFrame
- `RunService` : https://create.roblox.com/docs/reference/engine/classes/RunService

---

## Annexe : questions posées

| Question                                                         | Réponse      |
|------------------------------------------------------------------|--------------|
| Les jeux sont-ils stockés sur l'ordinateur ou dans le cloud ?    | Partie 1     |
| Un jeu Roblox peut-il se mettre sur Git ?                        | Partie 4     |
| Garder le jeu sur Roblox et le code sur Git ?                    | L'essentiel, partie 4 |
| Créer le dépôt et une branche pour les 3C                        | Partie 4     |
| Installer Rojo, plugin introuvable dans la Toolbox               | Partie 6     |
| Rojo connecté : comment enregistrer dans Git ?                   | Parties 4, 5 |
| Historiser les scènes avec Rojo ?                                | Partie 4     |
| La synchro a-t-elle envoyé les fichiers de Studio vers le PC ?   | Partie 2     |
| Écrire un script dans Studio puis le sauver sur le PC ?          | Partie 3     |
| Studio ne voit pas le dossier du projet (problème de chmod ?)    | `ROBLOX_LINUX.md`, Dépannage |
| Naviguer dans la scène, raccourcis clavier                       | Partie 8     |
| Sensibilité trop élevée au clic droit                            | `ROBLOX_LINUX.md`, Dépannage |
| Au lancement : une partie client et une partie serveur ?         | Partie 9     |
| Caméra aérienne qui suit le personnage (manche 1)                | Partie 10    |
| Relier le dépôt local à GitHub / GitLab                          | Partie 4     |
