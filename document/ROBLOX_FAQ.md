# Roblox — Guide du projet

Notes rassemblées pendant le développement de **THE LAST CANDIDATE** (premier
jeu Roblox), rangées par thème. L'installation de Studio sous Linux est dans
`ROBLOX_LINUX.md`. La génération de ressources par IA (images, 3D, sons) avec
ComfyUI est dans `COMFYUI_FAQ.md`.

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


### Une place ou plusieurs ?
Une experience peut contenir plusieurs places. On passe de l'une à l'autre
par **téléportation** (`TeleportService`) : le joueur quitte son serveur et
en rejoint un autre, avec un écran de chargement.

| | Une seule place (toutes les manches) | Une place par manche |
|---|---|---|
| Passage d'une manche à l'autre | Instantané, géré par un script | Téléportation : plusieurs secondes de chargement, échec possible (joueur perdu en route) |
| Garder les 16 joueurs ensemble | Automatique (même serveur) | Serveur réservé (`TeleportService:ReserveServer`) à créer à chaque manche |
| Scores, éliminés | En mémoire dans le script serveur | À transmettre d'une place à l'autre (`TeleportData` passe par le client : falsifiable) |
| Tester dans Studio | Toute la partie, avec *Test → Clients and Servers* | Les téléportations **ne marchent pas dans Studio** : chaque manche se teste seule |
| Rojo et Git | Un projet | Un projet par place, code partagé à organiser, chaque place publiée séparément |
| Caméra, contrôles, réglages par manche | Changés par script selon la manche en cours | Chaque place a ses propres réglages |
| Éliminés spectateurs | Simple : ils restent sur place | Il faut les téléporter aussi |

**Cas courant des jeux en manches** : une place **lobby** (attente,
matchmaking) qui téléporte un groupe vers un serveur réservé de la place
**jeu**, où s'enchaînent toutes les manches. Une seule téléportation, au
début.

**Côté Unity** : changer de place n'est pas un `SceneManager.LoadScene`, c'est
plutôt se déconnecter d'un serveur pour se reconnecter à un autre.

**Une caméra et des contrôles par manche, dans une seule place** : le serveur
annonce la manche en cours (par exemple un *Attribute* `Manche` posé sur
`ReplicatedStorage`), et chaque client l'écoute
(`GetAttributeChangedSignal("Manche")`) pour activer la bonne caméra
(`BindToRenderStep` / `UnbindFromRenderStep`) et les bons réglages
(`JumpHeight`, etc.). Les maps peuvent être rangées dans `ServerStorage` et
placées dans `Workspace` au début de leur manche.


### Des « scènes » comme dans Unity ?
Pas de scènes dans Roblox. Correspondances :

| Unity | Roblox |
|---|---|
| Scène | **Place**. Changer de place = **téléportation** vers un autre serveur (voir ci-dessus) |
| Charger une scène en mode additif | **Cloner un modèle** (la map d'une manche) dans `Workspace` |
| Prefab | **`Model`** (groupe d'objets, `Ctrl+G`) rangé dans `ServerStorage` ou `ReplicatedStorage` |
| Prefab partagé entre plusieurs projets | **Package** (modèle publié, mis à jour partout) |
| `Instantiate(prefab)` | `local copie = modele:Clone()` puis `copie.Parent = workspace` |
| `Destroy(objet)` | `objet:Destroy()` |
| Réglages d'éclairage par scène | Un seul `Lighting` par place : changer ses propriétés par script, ou échanger ses enfants (`Sky`, `Atmosphere`) |

**Organiser les 4 manches dans une seule place**, deux façons :

| | Toutes les maps dans `Workspace`, éloignées les unes des autres | Maps rangées dans `ServerStorage`, clonées au début de leur manche |
|---|---|---|
| Passer à la manche suivante | Déplacer les personnages (`personnage:PivotTo(...)`) vers l'autre map | Cloner la map dans `Workspace`, détruire l'ancienne, faire réapparaître les joueurs |
| Construire dans Studio | Tout est visible, simple | Une map rangée dans `ServerStorage` n'est pas visible dans la vue 3D : la sortir dans `Workspace` pour la modifier, puis la ranger |
| Performance | Tout est chargé chez tous les joueurs en permanence | Seule la map en cours est chargée ; une map détruite repart propre (plateformes effondrées de la manche 3…) |

**Activer / désactiver une map par script** : pas de `SetActive` dans
Roblox ; on **change son parent**.

| Unity | Roblox (script **serveur**) |
|---|---|
| `map.SetActive(false)` | `map.Parent = ServerStorage` : la map disparaît pour tous (plus affichée, plus de physique, ses `SpawnLocation` ne servent plus) |
| `map.SetActive(true)` | `map.Parent = workspace` : elle réapparaît, dans l'état où on l'a laissée |

- Fait **par le serveur**, le changement est répliqué à tous les joueurs ; fait
  par un client, il ne concerne que lui.
- Pratique pour travailler : toutes les maps restent dans `Workspace` en mode
  édition (on les voit, on les modifie) ; au lancement, le serveur range
  dans `ServerStorage` toutes celles qui ne sont pas la manche en cours.
- Inverse possible : ranger **toutes** les maps dans `ServerStorage` en mode
  édition, et laisser le serveur mettre la manche en cours dans `Workspace`.
  Mais une map dans `ServerStorage` n'apparaît pas dans la vue 3D : pour la
  modifier (ou placer son repère de caméra avec la barre de commandes), la
  glisser dans `Workspace` dans l'Explorateur (sa position est conservée),
  puis la ranger. Un script qui cherche chaque map **aux deux endroits**
  (`workspace:FindFirstChild(nom) or ServerStorage:FindFirstChild(nom)`)
  marche dans les deux cas, même si on oublie d'en ranger une.
- Le serveur range les maps **puis** annonce la manche (attribut `Manche`) ;
  côté client, attendre la map avec `WaitForChild(nom, 5)`, elle peut
  arriver un peu après l'attribut.
- Variante « repartir neuf » : `ServerStorage.Manche3:Clone()` dans
  `Workspace`, puis `:Destroy()` à la fin (plateformes effondrées remises à
  zéro).

Dans les deux cas : chaque map est un **`Model`** nommé (`Manche1`, `Manche2`…)
qui regroupe tout son décor, et la scène reste gérée dans Studio, pas par
Rojo.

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
| `LocalScript`    | Chez le joueur       | `.client.luau`  | `src/client/GestionManches.client.luau` |
| `ModuleScript`   | Appelé par d'autres  | `.luau`         | `src/shared/Config.luau`         |

### Créer un nouveau script
**Dans ce projet, un script se crée sur le PC, jamais dans Studio.**
1. Lancer `rojo serve` dans le terminal et cliquer sur *Connect* dans le
   plugin Rojo de Studio.
2. Créer un fichier dans le bon dossier de `src/`, avec la bonne extension
   (tableau ci-dessus), depuis l'éditeur de code ou le terminal, par exemple
   `touch src/client/CameraAerienne.client.luau`.
3. Enregistrer : le script apparaît aussitôt dans l'**Explorer** de Studio
   (par exemple `StarterPlayer > StarterPlayerScripts > Client`).
4. On écrit et modifie le code **uniquement dans le fichier du PC**. Dans
   Studio, on se contente de le lire et de lancer le jeu.

Le nom du fichier, sans l'extension, devient le nom du script dans Studio.

### Voir son script synchronisé dans Studio
1. **Rojo connecté** : `rojo serve` tourne dans le terminal, et le panneau du
   plugin Rojo (onglet *Plugins* → *Rojo*) affiche l'état connecté. Sinon,
   cliquer sur *Connect*.
2. **Ouvrir l'Explorer** s'il est caché : onglet *View* → *Explorer*.
3. **Déplier l'arborescence** avec les petites flèches :
   `StarterPlayer` → `StarterPlayerScripts` → `Client` → le script (nom du
   fichier sans l'extension, par exemple `Camera`).
4. **Double-clic** pour l'ouvrir et vérifier son contenu. Ne pas le modifier
   ici : Rojo l'écraserait.

**Vérifier que la synchro est active** : ajouter une ligne dans le fichier du
PC, enregistrer, et regarder le script changer aussitôt dans Studio.

**Pendant le test (`F5`)**, le script n'est pas exécuté depuis
`StarterPlayerScripts`. Les dossiers `Starter…` sont des **modèles** : au
lancement, Roblox en copie le contenu dans chaque joueur. Le script qui tourne
vraiment est dans `Players` → *ton nom* → `PlayerScripts` → `Client` →
`Camera` (côté Unity : `StarterPlayerScripts` serait le prefab, `PlayerScripts`
l'instance dans la scène). Les modifications faites pendant un test ne sont pas
reprises : arrêter (`Shift + F5`) et relancer.

**Pour info, la méthode Studio** (sans Rojo) : dans l'Explorer, survoler un
conteneur (`ServerScriptService`, `StarterPlayerScripts`…) → bouton `+` →
`Script`, `LocalScript` ou `ModuleScript`. Ici, à réserver aux essais
jetables, hors des dossiers gérés par Rojo (voir les pièges ci-dessous).

⚠️ **« X is not a ModuleScript »** au moment d'un `require` : le fichier a
une extension de script (`.client.luau` ou `.server.luau`), Rojo en a donc
fait un `LocalScript` ou un `Script`. Un module s'écrit **sans** `.client` ni
`.server` : `ConfigManche.luau`. Renommer le fichier suffit, Rojo remplace
l'objet dans Studio.

### Vérifier soi-même (Rojo lancé, Studio connecté)
1. Modifier `src/server/init.server.luau` → le script change aussitôt dans Studio ✅
2. Modifier ce script dans Studio → le fichier du PC ne bouge pas ❌
3. Ajouter une Part dans `Workspace` → aucun fichier n'apparaît sur le PC ❌

### ⚠️ Les pièges
- **Script modifié dans Studio** → écrasé à la prochaine modification du fichier.
- **Objet créé dans Studio à l'intérieur de `Server`, `Client` ou `Shared`**
  (script, `Configuration`, dossier…) → ces dossiers sont le reflet exact de
  `src/` : à la connexion suivante, Rojo **supprime** tout ce qui n'existe
  pas dans `src/`. Symptôme : l'objet disparaît d'une session de travail à
  l'autre. Pour un script : le copier sur le PC avant (voir partie 3). Pour
  un objet de réglages : le ranger **hors** de ces dossiers (directement dans
  `ReplicatedStorage`, `ServerStorage` ou une map), où Rojo n'y touche pas.
- **Après suppression d'un fichier `init`** (`init.server.luau`…), l'ancien
  script `Server` ou `Client` peut rester dans Studio **à côté** du nouveau
  dossier du même nom, et continuer à s'exécuter (`Hello world, from
  server!` dans Sortie). Rojo ne le gère plus : le supprimer à la main dans
  l'Explorateur (le **script**, pas le dossier), puis enregistrer.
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

#### Se connecter avec une clé SSH (recommandé)
Une **clé SSH** est une paire de fichiers :
- `~/.ssh/id_ed25519` → **clé privée**, reste sur le PC, ne se donne **jamais**
  à personne (ni copiée, ni envoyée, ni mise dans Git) ;
- `~/.ssh/id_ed25519.pub` → **clé publique**, celle qu'on donne à GitHub.

GitHub reconnaît ensuite le PC sans mot de passe.

1. Créer la clé (garder l'emplacement proposé, choisir une phrase de passe) :
   ```bash
   ssh-keygen -t ed25519 -C "email-du-compte-github"
   ```
   `-C` n'est qu'une **étiquette** collée à la fin de la clé, pour la
   reconnaître : elle ne sert pas à se connecter. On met l'email du compte
   GitHub (un Gmail convient), mais `"PC de Boris"` marcherait aussi.
2. Afficher la clé **publique** et la copier :
   ```bash
   cat ~/.ssh/id_ed25519.pub
   ```
3. GitHub → photo de profil → **Settings → SSH and GPG keys → New SSH key**.
   Titre : le nom du PC. Type : *Authentication Key*. Coller, valider.
4. Tester :
   ```bash
   ssh -T git@github.com
   ```
   La première fois, SSH demande si on fait confiance au serveur et affiche son
   empreinte (*fingerprint*) : la comparer avec celle publiée par GitHub
   (https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints),
   puis répondre `yes`. Réponse attendue : `Hi <compte>! You've successfully
   authenticated…`
5. Passer le dépôt de l'adresse HTTPS à l'adresse SSH :
   ```bash
   git remote set-url origin git@github.com:<compte>/<depot>.git
   git remote -v
   ```

Sur Ubuntu, le trousseau de GNOME retient la phrase de passe : elle n'est
demandée qu'une fois par session.

**Sans clé** : avec l'adresse HTTPS, *Git Credential Manager* ouvre le
navigateur pour se connecter. Ça marche aussi ; la clé SSH évite juste cette
étape.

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

Les choix faits pour chaque manche sont dans `3C.md`.

### Les contrôles fournis par Roblox
Sans rien coder, le personnage se déplace déjà sur les trois plateformes :

| Plateforme | Se déplacer | Sauter |
|---|---|---|
| Clavier | `W` `A` `S` `D` ; flèches ↑ ↓ (voir ci-dessous pour ← →) | `Espace` |
| Manette | Stick gauche | Bouton `A` (Xbox) / `✕` (PlayStation) |
| Mobile | Joystick virtuel à gauche | Bouton à l'écran, à droite |

Une manette branchée est détectée automatiquement, et le joueur peut passer
du clavier à la manette en cours de partie.

**Clavier AZERTY** : Roblox repère les touches par leur **position** sur le
clavier, pas par la lettre imprimée. `W A S D` correspond donc à `Z Q S D`
sur un clavier français, sans rien régler. Pour afficher la bonne lettre dans
une interface (« appuie sur Z »), utiliser
`UserInputService:GetStringForKeyCode(Enum.KeyCode.W)`, qui renvoie la lettre
selon le clavier du joueur.

### Les flèches du clavier ne déplacent pas le personnage
Normalement, dans les contrôles par défaut, **↑ et ↓ font avancer et
reculer**, mais **← et → font tourner la caméra** au lieu de déplacer le
personnage. Avec notre caméra `Scriptable` (manche 1), ← et → ne font donc
plus rien du tout.

Si ↑ et ↓ ne marchent pas non plus, vérifier ce que Roblox reçoit avec un
`LocalScript` temporaire :
```lua
local UserInputService = game:GetService("UserInputService")

UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		print(input.KeyCode)
	end
end)
```
Appuyer sur les flèches et lire **Output** :
- `Enum.KeyCode.Up`, `Down`, `Left`, `Right` : Roblox reçoit bien les
  flèches, c'est le comportement par défaut décrit au-dessus ;
- `Enum.KeyCode.KeypadEight`, `KeypadTwo`… : les flèches arrivent comme des
  touches du pavé numérique. Problème de Wine/Vinegar (Linux), pas du jeu :
  les joueurs sous Windows ou Mac ne l'auront pas ;
- rien du tout : la touche n'atteint pas Roblox (Wine, ou fenêtre de jeu sans
  le focus).

Supprimer le script de test ensuite.

**Pas de réglage sans script** : ni le menu du joueur (`Échap` →
*Settings*), ni les propriétés de `StarterPlayer` ne permettent de changer les
touches de déplacement. Roblox ne propose pas de reconfiguration des touches ;
les jeux qui le font ont leur propre menu, codé par le développeur. Pour que
← → déplacent le personnage, il faut un script (voir ci-dessous).

### Ajouter les flèches ← → au déplacement
Idée : ne pas réécrire les contrôles de Roblox, mais **passer juste après
eux** à chaque image et compléter la direction quand une flèche est enfoncée.

| Notion | Rôle |
|---|---|
| `require(module)` | Charge un `ModuleScript` et renvoie ce qu'il expose. `PlayerModule` en est un |
| `PlayerModule:GetControls()` | Renvoie le `ControlModule` (les contrôles de Roblox) |
| `controles:GetMoveVector()` | Direction voulue par les contrôles de Roblox à cette image (`ZQSD`, stick, joystick). `X` = droite, `Z` = `-1` vers l'avant, relatif à la caméra |
| `UserInputService:IsKeyDown(Enum.KeyCode.Left)` | La touche est-elle enfoncée en ce moment ? |
| `UserInputService:GetFocusedTextBox()` | Le joueur écrit-il dans un champ texte (chat) ? Si oui, ignorer les flèches |
| `joueur:Move(direction, true)` | Fait marcher le personnage dans `direction`, relative à la caméra (`true`) |
| Priorité `Enum.RenderPriority.Input.Value + 1` | Le `ControlModule` envoie sa direction à la priorité `Input` : passer juste après pour avoir le dernier mot |

Raisonnement, à chaque image :
1. Si le joueur écrit dans le chat : ne rien faire.
2. Additionner les directions des flèches enfoncées (↑ = `(0, 0, -1)`,
   ↓ = `(0, 0, 1)`, ← = `(-1, 0, 0)`, → = `(1, 0, 0)`).
3. Aucune flèche : ne rien faire, les contrôles de Roblox s'appliquent seuls.
4. Sinon : direction = `GetMoveVector()` + flèches. Si sa longueur
   (`.Magnitude`) dépasse 1, la ramener à 1 (`.Unit`) : en diagonale, ou si
   ↑ est compté deux fois (Roblox gère déjà ↑ ↓), le personnage n'ira pas
   plus vite.
5. `joueur:Move(direction, true)`.

Associer chaque touche à sa direction avec une **table** (un dictionnaire) :
```lua
local DIRECTIONS_FLECHES = {
	[Enum.KeyCode.Up] = Vector3.new(0, 0, -1),
	[Enum.KeyCode.Down] = Vector3.new(0, 0, 1),
	[Enum.KeyCode.Left] = Vector3.new(-1, 0, 0),
	[Enum.KeyCode.Right] = Vector3.new(1, 0, 0),
}

for touche, direction in DIRECTIONS_FLECHES do
	-- touche = la clé, direction = la valeur
end
```

Avec la caméra par défaut (autres manches), ← → continueraient aussi de
tourner la caméra : ce script est à réserver à la manche 1, ou à compléter.

### Régler la vitesse de marche
La vitesse est la propriété **`WalkSpeed`** du `Humanoid`, en studs par
seconde (défaut : **16**). Même logique que le saut :

| Méthode | Comment | Quand |
|---|---|---|
| Sans script | `StarterPlayer` → *Properties* → `CharacterWalkSpeed` | Vaut pour toute la place |
| Script serveur | `humanoid.WalkSpeed = VITESSE_MARCHE` dans la fonction appelée à chaque apparition (même schéma que `ReglagesPersonnage`) | Réglable manche par manche : la bonne méthode ici |
| Essai en direct | Pendant un test (`F5`) : Explorer → `Workspace` → ton personnage → `Humanoid` → modifier `WalkSpeed` dans *Properties* | Pour **calibrer** sans relancer : on essaie des valeurs, puis on reporte la bonne dans le script |

Pour régler la vitesse **depuis l'éditeur** sans toucher au code : un
*Attribute* lu par le script (voir partie 11).

L'essai en direct n'est pas enregistré : il disparaît à l'arrêt du test.
Côté serveur, la valeur posée est vue par tous les joueurs, et un joueur ne
peut pas l'augmenter pour lui-même (sauf triche, que le serveur devra
surveiller plus tard).

### Bloquer l'avant / l'arrière (déplacement latéral seulement)
Pour un jeu de plateforme vu de côté (manche 3) : ne garder que gauche /
droite. Même principe que pour les flèches : **passer juste après les
contrôles de Roblox** et corriger la direction, ce qui marche pour le
clavier, la manette **et** le joystick mobile (on corrige la direction
calculée, pas les touches).
```lua
local PlayerModule = require(joueur:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local controles = PlayerModule:GetControls()

local function deplacementLateral()
	local direction = controles:GetMoveVector()           -- X = droite, Z = avant/arrière
	joueur:Move(Vector3.new(direction.X, 0, 0), true)     -- on garde seulement X
end

RunService:BindToRenderStep("DeplacementLateral", Enum.RenderPriority.Input.Value + 1, deplacementLateral)
```
- `true` dans `Move` : direction relative à la caméra. Caméra de côté
  tournée vers `-Z` → droite de l'écran = `+X` = sens du parcours.
- Seulement pendant la manche concernée : `UnbindFromRenderStep` en sortant.
- Si le personnage dérive quand même en profondeur (chocs, pentes) : le
  bloquer physiquement sur le plan du parcours (contrainte, ou correction de
  sa position `Z`), à ajouter si on le constate.
- Version complète dans le projet : `src/client/FiltreDeplacement.client.luau`
  (lit `AvanceGaucheDroite` / `AvanceAvantArriere` sur le personnage ;
  attribut absent = autorisé). Il utilise l'**expression `if`** de Luau,
  équivalent du ternaire `condition ? a : b` de C# :
  `local x = if gaucheDroite then direction.X else 0`.
- **Pas de propriété simple** (ni sur le `Humanoid`, ni sur `StarterPlayer`)
  pour interdire un axe de déplacement. La seule solution « moteur » est
  physique : une **`PlaneConstraint`** qui garde la `HumanoidRootPart` sur
  un plan (deux `Attachment` reliés), à ajouter par script à chaque
  apparition du personnage. Elle empêche de **sortir** du plan, mais pas
  d'**essayer** : avec `Z` / `S`, le personnage se tourne vers la caméra et
  marche sur place. D'où le filtrage de la direction côté client, éventuellement
  complété par la contrainte contre les dérives (chocs).
- **Le serveur ne peut pas le faire seul** : les commandes du joueur ne
  passent que par son client. Le serveur décide de la règle et la pose en
  *Attribute* sur le personnage
  (`personnage:SetAttribute("AvanceAvantArriere", false)`, répliqué), le
  client la lit et filtre la direction. Exemple : `ReglagesPersonnage`
  (serveur) pose `AvanceGaucheDroite` / `AvanceAvantArriere`.
- Bloquer seulement des **touches** (`Z`, `S` avec `ContextActionService`)
  ne suffit pas : le stick et le joystick mobile ont un axe continu.

### Qui gère les contrôles : le `PlayerModule`
Au lancement, Roblox ajoute dans les `PlayerScripts` de chaque joueur un
script **`PlayerModule`**, avec deux parties :
- **`ControlModule`** : lit le clavier, la manette ou l'écran tactile, choisit
  le bon mode selon le **dernier appareil utilisé**, affiche le joystick et le
  bouton de saut sur mobile, et transmet la direction au `Humanoid`
  (`Humanoid:Move`). La direction est calculée **par rapport à la caméra** :
  avec la caméra fixe de la manche 1, haut = nord.
- **`CameraModule`** : la caméra par défaut (ignorée quand notre script met la
  caméra en `Scriptable`).

Visible pendant un test : `Players` → ton nom → `PlayerScripts` →
`PlayerModule`.

**`Infinite yield` sur `WaitForChild("PlayerModule")`** : lister ce que
contient vraiment `PlayerScripts` au lancement (script client temporaire) :
```lua
for _, enfant in joueur:WaitForChild("PlayerScripts"):GetChildren() do
	print("[Diagnostic] PlayerScripts :", enfant.Name, enfant.ClassName)
end
```
**Filtrer les déplacements sans `PlayerModule`** (version du projet :
`src/client/FiltreDeplacement.client.luau`) : lire la direction que prend
le personnage, `humanoid.MoveDirection` (dans le monde, quel que soit
l'appareil), mettre à zéro l'axe interdit, puis `humanoid:Move(direction,
false)` (`false` = dans le monde). Branché sur `RunService.PreSimulation` :
à chaque image, **juste avant la physique**, donc après la lecture des
commandes. Valable parce que les caméras du jeu regardent toutes vers `-Z`
(écran gauche / droite = `X`, haut / bas = `Z`).

⚠️ **Constaté ensuite dans ce projet** : même avec une direction filtrée
bien à zéro, `humanoid:Move(...)` appelé dans `PreSimulation` **ne suffit
pas**, le personnage avance quand même dans l'axe bloqué : les contrôles de
Roblox réimposent leur direction après nous. Conclusion : ne pas filtrer
l'**intention**, bloquer le **mouvement** lui-même (physique) :
- aucun déplacement (manche 2) : `WalkSpeed = 0` (réglage serveur) ;
- un seul axe bloqué (manche 3) : à chaque image **après la physique**
  (`RunService.PostSimulation`), remettre à zéro la vitesse de la
  `HumanoidRootPart` sur cet axe (`AssemblyLinearVelocity`) et la replacer
  sur sa position de référence (le client est propriétaire de la physique de
  son personnage, la correction est donc transmise aux autres).
  Version du projet : `src/client/FiltreDeplacement.client.luau`
  (`RunService.PostSimulation`, position de référence relevée quand l'axe
  devient bloqué, oubliée à chaque nouveau personnage). Déplacer la
  `HumanoidRootPart` (`racine.CFrame = racine.CFrame + décalage`) déplace
  tout le personnage, ses pièces y sont soudées.

Constaté dans ce projet (décembre 2026) : `PlayerModule` n'arrive jamais
dans `PlayerScripts` (attente infinie), alors que le personnage se déplace
au clavier et qu'aucun objet de la place ne le remplace. Ne pas bâtir de
fonctionnalité qui dépend du `PlayerModule` sans avoir vérifié sa présence.

Le message de la Sortie tient sur plusieurs lignes : la 1ʳᵉ
(`Infinite yield possible on '...'`) dit quel objet manque, les lignes
`Stack Begin` / `Script ..., Line 18` / `Stack End` disent où le script
attend. ⚠️ Un script nommé `PlayerModule` placé dans
`StarterPlayerScripts` **remplace** celui de Roblox (avec toutes ses
commandes) : éviter ce nom.

### Les paramètres du joueur
Dans le menu Roblox (`Échap` → *Settings*), chaque joueur peut choisir son
**mode de déplacement** (clavier ou *Click to Move* sur ordinateur, type de
joystick sur mobile) et son **mode de caméra**. Ces choix ne s'appliquent que
si le jeu laisse la propriété correspondante de `StarterPlayer` sur
`UserChoice` (valeur par défaut). Une autre valeur **impose** le mode à tout
le monde, et le menu indique que le choix est fixé par le développeur
(*Set by Developer*).


**Sur l'objet `Player`** (Explorateur → `Players` → nom du joueur, à ne pas
confondre avec le personnage dans `Workspace`) on retrouve
`DevComputerMovementMode` et `DevTouchMovementMode` : la copie, pour ce
joueur, des réglages de `StarterPlayer`. Un script peut les changer pour un
seul joueur. Valeur **`Scriptable`** : Roblox **arrête de déplacer** le
personnage (plus de `ZQSD`, de stick, ni de joystick à l'écran) ; c'est aux
scripts du jeu de lire les commandes et d'appeler `humanoid:Move`. Contrôle
total, mais sur mobile il faut alors fabriquer son propre joystick.

### Régler les contrôles sans script : propriétés de `StarterPlayer`
| Propriété | Effet |
|---|---|
| `DevComputerMovementMode` | Mode de déplacement sur ordinateur. `KeyboardMouse` retire le *Click to Move* (cliquer au sol pour que le personnage y aille seul). Par défaut `UserChoice` : le joueur choisit dans ses paramètres Roblox. |
| `DevTouchMovementMode` | Joystick mobile. `DynamicThumbstick` : il apparaît là où le pouce se pose. `Thumbstick` : cercle fixe en bas à gauche. Par défaut `UserChoice`. |
| `EnableMouseLockOption` | `false` retire le *Shift Lock* (verrouillage de la souris au centre de l'écran avec `Shift`). |

### Bloquer le saut
Le saut dépend de la **hauteur de saut** du `Humanoid` : à 0, le personnage
ne décolle plus, et le bouton de saut disparaît sur mobile. Selon la case
`UseJumpPower`, Roblox lit soit `JumpHeight` (hauteur en studs, défaut 7,2),
soit `JumpPower` (force, défaut 50).

**Méthode 1, sans script : propriétés de `StarterPlayer`** (appliquées à
chaque personnage qui apparaît)
1. Explorer → clic sur `StarterPlayer`.
2. Fenêtre *Properties* (onglet *View* → *Properties* si elle est cachée),
   section **Character** :
   - regarder `CharacterUseJumpPower` : décochée → mettre
     `CharacterJumpHeight` à `0` ; cochée → mettre `CharacterJumpPower` à `0`.
     Mettre les deux à 0 évite de se tromper.
3. Enregistrer la place (*File → Save to Roblox*) : ce réglage fait partie
   de la place, pas des fichiers du projet. Rojo n'y touche pas, car
   `default.project.json` ne déclare pas de `$properties` pour
   `StarterPlayer`.

⚠️ Ce réglage vaut pour **toute la place**. Si les 4 manches sont dans la
même place, la manche 3 (obby) a besoin du saut : il faudra alors passer à la
méthode 2.

**Méthode 2, par script : réglage manche par manche**
Côté serveur, mettre `humanoid.JumpHeight = 0` sur chaque personnage au début
de la manche 1, et remettre la valeur normale pour la manche 3. Le serveur
est le bon endroit : la valeur est vue par tout le monde, et un joueur ne peut
pas la remettre lui-même. Le personnage étant recréé à chaque apparition, il
faut aussi l'appliquer aux nouveaux personnages (`player.CharacterAdded`).
Exemple dans le projet : `src/server/ReglagesPersonnage.server.luau`.

**Le schéma « chaque personnage de chaque joueur »** (à réutiliser pour
tout réglage de personnage côté serveur) :
- `Players.PlayerAdded` : un joueur arrive → on écoute son `CharacterAdded` ;
- `CharacterAdded` : un personnage apparaît (arrivée, *Reset*, réapparition)
  → on applique le réglage ;
- on traite aussi les joueurs et personnages **déjà présents** au démarrage du
  script (`Players:GetPlayers()`, `joueur.Character`) : dans Studio, le
  joueur peut arriver avant que le script ne tourne ;
- `personnage:WaitForChild("Humanoid")` attend que le `Humanoid` existe ;
- `UseJumpPower = false` force Roblox à lire `JumpHeight`.

**Pourquoi la boucle *et* `PlayerAdded` ?** Ils ne couvrent pas les mêmes
joueurs :
- la boucle `for ... in Players:GetPlayers()` s'exécute **une seule fois**, au
  démarrage du script, sur les joueurs présents **à cet instant**, puis elle
  se termine. Elle n'attend personne ;
- `PlayerAdded:Connect(...)` ne fait rien tout de suite : il enregistre la
  fonction, que Roblox appellera pour **chaque joueur qui arrivera ensuite**.

Sur un vrai serveur, le script démarre avant tout le monde : la boucle ne
trouve personne et c'est `PlayerAdded` qui fait tout le travail. Dans Studio,
le joueur peut arriver avant : c'est la boucle qui le rattrape.

**Ordre** : brancher `PlayerAdded` **avant** la boucle. Dans l'autre sens, un
joueur qui arriverait entre la fin de la boucle et le branchement ne serait
vu par aucun des deux.

Côté Unity : la boucle ressemble à un `FindObjectsOfType` dans `Start()`
(ce qui existe déjà), `PlayerAdded` à un abonnement à un événement (ce qui
arrivera).

**Tester** : `F5`, `Espace` ne fait plus rien. Pour le mobile : onglet
*Test* → *Device* (émulateur), choisir un téléphone et vérifier que le bouton
de saut a disparu.

---

## 8. Studio : naviguer dans la scène et raccourcis clavier

La liste complète (et modifiable) des raccourcis est dans Studio :
**File → Advanced → Customize Shortcuts**. En cas de doute, c'est la référence.

### Studio en français : correspondance des noms
Ce guide et la documentation Roblox utilisent les noms **anglais**. Studio
de l'utilisateur est **en français**. Traductions probables, **à confirmer**
(corriger ce tableau avec les libellés réels au fur et à mesure) :

| Anglais (guide, docs) | Français (Studio) | Confirmé |
|---|---|---|
| *File* | Fichier | |
| *Save to Roblox* | Enregistrer sur Roblox | |
| *Studio Settings* | Paramètres de Studio | |
| *Game Settings* | Paramètres du jeu | |
| *View* (onglet) | Affichage | |
| *Explorer* | Explorateur | |
| *Properties* | Propriétés | |
| *Output* | Sortie | |
| *Attributes* / *Add Attribute* | Attributs / Ajouter un attribut | |
| *Test* (onglet) | Test | |
| *Play* (`F5`) / *Stop* (`Shift + F5`) | Jouer / Arrêter | |
| *Clients and Servers* | Clients et serveurs | |
| *Device* (émulateur) | Appareil | |
| *Developer Console* (`F9`) | Console du développeur | |

Les noms des objets et des propriétés (`Workspace`, `StarterPlayer`,
`WalkSpeed`, `Humanoid`…) et le code restent en anglais dans toutes les
langues.

Vocabulaire du code, en anglais : **module** se dit aussi **module**
(l'objet Roblox : **`ModuleScript`**) ; script serveur = **`Script`** ;
script client = **`LocalScript`**.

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

Interface de Studio trop grande ou trop petite : ce n'est pas un réglage de
Studio mais de Wine/Vinegar (échelle Qt + DPI de Wine), voir
`ROBLOX_LINUX.md`, Dépannage.


### Déplacer un objet verticalement
- **Outil Déplacer** (`Ctrl+2`) : des flèches apparaissent sur l'objet ;
  tirer la **flèche verte** (axe `Y`, vertical). Rouge = `X`, bleu = `Z`.
- **Valeur exacte** : **Propriétés** → `Position` → modifier le 2ᵉ nombre
  (`Y`).
- Glisser l'objet lui-même à la souris (sans flèche) le fait **glisser sur
  les surfaces** (il se pose dessus) : pas de mouvement vertical libre.
- Le déplacement se fait par **pas** de la grille (onglet **Modèle**) : pas
  trop grand → mouvement par sauts ; décocher la grille pour un réglage fin.
- Option **Collisions** (onglet **Modèle**) cochée : l'objet refuse de
  traverser les autres en se déplaçant ; la décocher pour l'enfoncer dans un
  sol ou un mur.

### Construire une scène de test (maquette en blocs)
Avant le vrai décor : une **maquette en blocs** (*greybox*, comme ProBuilder
dans Unity) pour tester caméra et contrôles.

- **Une map = un `Model`** dans `Workspace` (`Manche1`, `Manche2`…), qui
  regroupe tout son décor. Maps **éloignées les unes des autres** (par
  exemple `Manche1` autour de `X = 0`, `Manche2` vers `X = 200`).
- **Ajouter une Part** : survoler le modèle dans l'Explorateur → `+` →
  `Part`. Régler `Size` et `Position` dans **Propriétés** (plus précis qu'à
  la souris), cocher `Anchored`.
- **Outils** : déplacer `Ctrl+2`, redimensionner `Ctrl+3`, tourner `Ctrl+4`,
  dupliquer `Ctrl+D`. La grille d'alignement (déplacement par pas de
  1 stud, rotation par pas de 15°…) se règle dans l'onglet **Modèle**
  (*Model*).
- **Point d'apparition** : `+` → `SpawnLocation`. S'il y en a plusieurs
  actifs, Roblox en choisit un **au hasard** : pour tester une manche, ne
  laisser `Enabled` coché que sur le sien. Plus tard, le serveur placera
  lui-même les joueurs au début de chaque manche.
- **Un personnage factice** (la RH de la manche 2) : onglet **Avatar** →
  *Rig Builder* → R15 → un mannequin apparaît, à ranger dans la map.
- Repère : le **nord** (haut de l'écran des caméras aériennes) est le côté
  `-Z`.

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

### Qui calcule la physique ? (*network ownership*)
Chaque objet qui bouge a un **propriétaire réseau** : l'ordinateur qui
calcule sa physique. Pour le personnage d'un joueur, c'est **son client** :
c'est pour ça que les déplacements répondent sans délai. Conséquence : quand
deux joueurs se percutent (manche 4), chacun calcule sa partie du choc de
son côté, avec le décalage du réseau, et les poussées sont peu fiables. Les
jeux de ce genre font souvent **décider la poussée par le serveur** (qui
l'applique à la cible ou la transmet à son client). À prototyper tôt.
Pour un objet non joueur : `part:SetNetworkOwner(nil)` le confie au serveur.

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

### Les services : les grands dossiers de l'Explorateur
Les dossiers du premier niveau de l'Explorateur sont des **services** : des
conteneurs fournis par Roblox, chacun avec ses règles (qui le voit, est-ce que
les scripts qui s'y trouvent s'exécutent).

| Service | Contenu | Serveur le voit | Clients le voient | Scripts exécutés ? | Côté Unity |
|---|---|---|---|---|---|
| `Workspace` | Le **monde 3D** : map, décor, personnages, boutons de candidature | Oui | Oui | `Script` oui | La hiérarchie de la scène |
| `ServerScriptService` | Les **scripts serveur** (`src/server/`) | Oui | **Non** | `Script` oui | Les scripts « managers » côté serveur |
| `ServerStorage` | Des **objets rangés** pour le serveur : maps des autres manches, modèles à cloner, réglages (`Configuration`) | Oui | **Non** | **Non** : rien n'y tourne | Des prefabs / ressources pas encore instanciés |
| `ReplicatedStorage` | Ce qui sert **aux deux côtés** : modules partagés (`src/shared/`), `RemoteEvent`, objets à afficher chez les clients | Oui | Oui | **Non** (modules chargés avec `require`) | Ressources partagées |
| `StarterPlayer` | **Réglages des joueurs** (propriétés : vitesse, saut, caméra, contrôles) + deux dossiers modèles | Oui | Oui | Non (copiés ailleurs) | Le prefab du joueur |
| ↳ `StarterPlayerScripts` | `LocalScript` copiés **une fois** dans chaque joueur (`src/client/`) | | | Après copie | |
| ↳ `StarterCharacterScripts` | Scripts copiés dans le **personnage** à chaque apparition | | | Après copie | |
| `StarterGui` | Interface (écrans, boutons) copiée dans chaque joueur | Oui | Oui | Après copie | Les Canvas UI |
| `Players` | Les **joueurs connectés** (vide en mode édition) | Oui | Oui | — | — |
| `Lighting`, `SoundService` | Éclairage, ciel ; réglages du son | Oui | Oui | — | Lighting Settings, Audio |

**`ReplicatedStorage` ou `ServerStorage` ?** Les deux servent à **ranger**
(rien n'y tourne tout seul). La différence : **qui y a accès**.
- `ReplicatedStorage` est **répliqué** (copié) chez chaque client : le serveur
  et les joueurs le voient. Pour ce que les clients doivent connaître : la
  manche en cours (attribut `Manche`), les modules partagés (`src/shared/`),
  plus tard les `RemoteEvent` (messages client ↔ serveur), les objets que le
  client affiche lui-même.
- `ServerStorage` reste **sur le serveur** : les joueurs ne le reçoivent pas,
  ne peuvent ni le lire ni le modifier. Pour les réglages
  (`ReglagesPersonnage`), les maps en attente, tout ce qu'un tricheur ne doit
  pas voir. Aussi plus léger : rien n'est envoyé aux joueurs.

À retenir :
- **« Server »** dans le nom = invisible pour les joueurs : sûr pour le code
  et les réglages qu'un tricheur ne doit pas lire.
- **« Storage »** dans le nom = on y range, rien n'y tourne.
- **« Starter »** dans le nom = modèle copié dans chaque joueur ou personnage.

### `StarterPlayer`, `StarterPlayerScripts` et `StarterCharacterScripts` en détail

#### Vue d'ensemble
```
StarterPlayer                    ← réglages des joueurs (propriétés)
├─ StarterPlayerScripts          ← modèle copié UNE FOIS dans chaque joueur
│  └─ Client  (src/client/)
│     └─ Camera
└─ StarterCharacterScripts       ← modèle copié dans CHAQUE personnage, à chaque apparition
```
Rien ne s'exécute dans `StarterPlayer` lui-même : ses deux dossiers sont des
**modèles**. Roblox copie leur contenu ailleurs, et c'est la **copie** qui
tourne.

#### `StarterPlayer` : les réglages des joueurs
Ses propriétés (fenêtre **Propriétés**) sont appliquées à chaque joueur et à
chaque personnage qui apparaît. Sans script, mais valables pour **toute la
place**.

| Propriété | Effet | Défaut |
|---|---|---|
| `CharacterWalkSpeed` | Vitesse de marche (studs/s) | 16 |
| `CharacterUseJumpPower` | Saut réglé par `JumpPower` (coché) ou `JumpHeight` (décoché) | selon la place |
| `CharacterJumpHeight` / `CharacterJumpPower` | Hauteur / force du saut (0 = pas de saut) | 7,2 / 50 |
| `AutoJumpEnabled` | Saut automatique devant un obstacle (mobile) | coché |
| `LoadCharacterAppearance` | Charger l'avatar du joueur (décoché = personnage gris par défaut) | coché |
| `CameraMode` | `Classic` (3e personne) ou `LockFirstPerson` | `Classic` |
| `CameraMinZoomDistance` / `CameraMaxZoomDistance` | Bornes du zoom de la caméra par défaut | 0,5 / 128 |
| `DevComputerMovementMode` / `DevTouchMovementMode` | Mode de déplacement (clavier, *Click to Move*, type de joystick) ; `UserChoice` = au choix du joueur | `UserChoice` |
| `DevComputerCameraMovementMode` / `DevTouchCameraMovementMode` | Mode de caméra par défaut | `UserChoice` |
| `EnableMouseLockOption` | Autoriser le *Shift Lock* | coché |
| `NameDisplayDistance` / `HealthDisplayDistance` | Distance d'affichage du nom / de la barre de vie au-dessus des têtes (0 = jamais) | 100 |

Deux objets spéciaux, à placer directement dans `StarterPlayer` :
- un modèle nommé **`StarterCharacter`** remplace l'avatar de **tous** les
  joueurs par ce modèle (tout le monde a le même corps) ;
- un `Humanoid` nommé **`StarterHumanoid`** sert de modèle au `Humanoid` de
  chaque personnage (vitesse, saut, vie…).

Pour la manche 1 (avatar du joueur + tenue de bureau, M1-P3), on garde les
avatars : pas de `StarterCharacter`.

#### Cycle de vie : qui est copié quand
```
Le joueur rejoint la partie
  └─ StarterPlayerScripts  ──copie──►  Players › joueur › PlayerScripts   (une seule fois)

Le personnage apparaît
  └─ StarterCharacterScripts ──copie──►  Workspace › personnage            (copie n° 1)

Le personnage meurt / Reset
  ├─ l'ancien personnage est détruit, avec ses scripts
  └─ le nouveau personnage apparaît
       └─ StarterCharacterScripts ──copie──►  Workspace › personnage       (copie n° 2, relancée de zéro)

Pendant tout ce temps, les scripts de PlayerScripts continuent de tourner.
```

#### Comparaison
| | `StarterPlayerScripts` | `StarterCharacterScripts` |
|---|---|---|
| Copié dans | Le **joueur** : `Players` → nom → `PlayerScripts` | Le **personnage** : `Workspace` → nom du joueur |
| Quand | **Une fois**, à l'arrivée du joueur | **À chaque apparition** du personnage |
| À la mort / au *Reset* | Continue de tourner, garde ses variables | Détruit avec le personnage, puis recopié et relancé de zéro |
| `LocalScript` | ✅ S'exécute chez le joueur | ✅ S'exécute chez le joueur |
| `Script` (serveur) | ❌ Ne s'exécute pas | ✅ S'exécute sur le serveur (le personnage est dans `Workspace`) |
| Accès au personnage | `Players.LocalPlayer.Character` (peut valoir `nil`) + `CharacterAdded` à chaque apparition | Il est autour du script : `script.Parent` (voir piège Rojo) |
| Gérer la réapparition | À faire soi-même (comme la caméra : détecter une nouvelle `HumanoidRootPart`) | Rien à faire : le script repart de zéro avec le nouveau corps |
| Côté Unity | Un gestionnaire qui survit toute la partie | Un composant posé sur le prefab du joueur, détruit et réinstancié avec lui |

#### Client ou serveur : ce n'est pas le dossier qui décide
Erreur fréquente : croire que `StarterCharacterScripts` = serveur et
`StarterPlayerScripts` = client. Deux questions **indépendantes** :
- **le type de script** décide **où** il s'exécute : `LocalScript` →
  client, `Script` → serveur ;
- **le dossier** décide **combien de temps** il vit : toute la partie
  (joueur) ou le temps d'un personnage.

| | Client (`LocalScript`) | Serveur (`Script`) |
|---|---|---|
| **Toute la partie** | `StarterPlayerScripts` | `ServerScriptService` |
| **Le temps d'un personnage** | `StarterCharacterScripts` | `StarterCharacterScripts`, ou `ServerScriptService` + `CharacterAdded` |

Un `Script` serveur dans `StarterCharacterScripts` est copié dans **chaque**
personnage : 16 joueurs = 16 copies sur le serveur. Pour une règle commune à
tous, on préfère **un seul** script dans `ServerScriptService` qui parcourt les
joueurs (comme `ReglagesPersonnage`).

#### Ce que Roblox y met déjà
| Où, pendant la partie | Script de Roblox | Rôle |
|---|---|---|
| `PlayerScripts` | `PlayerModule` | Caméra (`CameraModule`) et contrôles (`ControlModule`) par défaut |
| `PlayerScripts` | `RbxCharacterSounds` | Sons du personnage (pas, saut…) |
| Personnage | `Animate` | Animations (marche, course, inactivité, emotes) |
| Personnage | `Health` | Régénération de la vie |

Placer dans `StarterPlayerScripts` ou `StarterCharacterScripts` un script
portant **le même nom** que l'un d'eux **remplace** celui de Roblox. Utile
pour personnaliser les animations (`Animate`) ; à éviter par accident :
un script nommé `PlayerModule` supprime toute la caméra et tous les contrôles.

#### Lequel choisir ?
- Ça doit **durer toute la partie**, ou ça concerne le **joueur** (caméra,
  interface, contrôles, sons d'ambiance) → `StarterPlayerScripts`.
- Ça concerne **ce corps-là** et ça doit repartir de zéro à chaque
  apparition (effet attaché au personnage, animation, son de pas) →
  `StarterCharacterScripts`.
- Ça concerne **tous les joueurs** et ça doit être sûr (règles, réglages
  imposés, scores) → un `Script` dans `ServerScriptService`, qui parcourt les
  joueurs (`PlayerAdded`, `CharacterAdded`).

Exemples du projet :

| Besoin | Où | Pourquoi |
|---|---|---|
| Caméra aérienne (manche 1) | `StarterPlayerScripts` | Dure toute la partie, se recale elle-même |
| Flèches ← → (M1-K6) | `StarterPlayerScripts` | Contrôles du joueur, toute la partie |
| Saut bloqué, vitesse (M1-K2, M1-P6) | `ServerScriptService` | Imposé à tous, le joueur ne doit pas pouvoir le changer |
| Signe « c'est moi » (M1-C6 : contour, cercle au sol) | `StarterCharacterScripts` (`LocalScript`) | Visible par le joueur seul, attaché à son corps, recréé à chaque apparition |
| Animations de joie / dépit (`3C.md`, 1.3.6) | `StarterCharacterScripts` (`Animate` personnalisé) ou script client | Liées au corps |

#### Voir les copies pendant un test
- `Players` → ton nom → `PlayerScripts` → `Client` → `Camera`
- `Workspace` → ton nom (le personnage) → `Animate`, `Health` et les copies
  de `StarterCharacterScripts`

Modifier ces copies pendant un test ne sert à rien : elles sont recréées au
prochain lancement (ou à la prochaine apparition).

#### Avec Rojo
Seul `StarterPlayerScripts` est relié à `src/client/` pour l'instant. Pour
utiliser `StarterCharacterScripts`, ajouter une entrée dans
`default.project.json` :
```json
"StarterPlayer": {
  "StarterPlayerScripts": {
    "Client": { "$path": "src/client" }
  },
  "StarterCharacterScripts": {
    "Character": { "$path": "src/character" }
  }
}
```
⚠️ **Piège** : Rojo crée un **dossier** `Character` qui sera copié dans le
personnage. Le parent d'un script de `src/character/` est donc ce dossier, pas
le personnage : utiliser `script.Parent.Parent`, ou plus sûr
`script:FindFirstAncestorOfClass("Model")`.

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

### Et sans script ?
Les propriétés de `StarterPlayer` (section *Camera*) règlent la caméra de
Roblox, mais ne permettent pas la caméra de la manche 1 :

| Propriété | Ce qu'elle permet | Pour la manche 1 |
|---|---|---|
| `CameraMinZoomDistance` / `CameraMaxZoomDistance` | Bornes du zoom. Les deux à la même valeur = **distance fixe** | ✅ Zoom fixe (M1-C2) |
| `CameraMode` | `Classic` (3e personne) ou `LockFirstPerson` | — |
| `DevComputerCameraMovementMode` / `DevTouchCameraMovementMode` | `Classic` (le joueur tourne la caméra), `Follow` (la caméra se replace derrière le personnage), `Orbital`… | ❌ Aucun mode n'impose un angle et une orientation fixes |
| `DevCameraOcclusionMode` | `Zoom` (la caméra avance devant un mur) ou `Invisicam` (les murs deviennent transparents) | — |
| `EnableMouseLockOption` | Active ou non le *Shift Lock* | — |

Ce qui manque sans script : **angle de plongée fixe** (M1-C3), **orientation
fixe** (M1-C1 : le joueur pourrait toujours tourner la caméra au clic droit ou au
stick droit), champ de vision, douceur du suivi. La caméra de Roblox suit
aussi le personnage en hauteur.

Le mode `Orbital` s'en approche (hauteur et angle réglables, rotation
limitable), mais ses réglages se posent sous forme d'objets *Value* dans la
caméra du joueur, qui n'existe que pendant la partie : il faut quand même un
script. Un script, c'est aussi la possibilité de changer de caméra à chaque
manche.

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

### Les réglages décidés (`3C.md`, 1.1)
| Réglage | Valeur | Dans le script |
|---|---|---|
| Angle de plongée | 60° | Constante `ANGLE` |
| Distance caméra → personnage | 55 studs | Constante `DISTANCE` |
| Champ de vision | 50° | `camera.FieldOfView` |
| Vitesse de rattrapage | 10 | Constante utilisée dans le lissage |
| Rotation, zoom | Interdits | Rien à faire : en `Scriptable`, Roblox ignore ces commandes |

Regrouper ces valeurs **en haut du script**, en constantes (noms en
MAJUSCULES) : pour calibrer, on ne touche qu'à ces lignes.

### De l'angle et de la distance au décalage (trigonométrie)
La caméra est sur un triangle rectangle dont la distance est l'hypoténuse :
```
   caméra ●
          |\
 hauteur  | \  DISTANCE
          |  \
          |___\ ANGLE
          recul  personnage
```
- `hauteur = DISTANCE * math.sin(angle)` → 55 × sin 60° ≈ 47,6
- `recul   = DISTANCE * math.cos(angle)` → 55 × cos 60° = 27,5
- Les fonctions `math.sin` / `math.cos` attendent des **radians** :
  convertir avec `math.rad(60)`.
- Décalage = `Vector3.new(0, hauteur, recul)`. Il ne change jamais : le
  calculer **une seule fois**, hors de la fonction appelée à chaque image.

Avec un recul vers `+Z`, la caméra regarde vers `-Z` : **le haut de l'écran
(le « nord ») est le côté `-Z` de la map**. À savoir pour construire l'arène.

### Le raisonnement, à chaque image
1. Trouver le personnage, puis sa `HumanoidRootPart`. Absente : ne rien
   faire pour cette image (`return`).
2. `CameraType = Scriptable` et `FieldOfView = 50`. Les remettre à chaque
   image ne coûte rien et évite que Roblox reprenne la main (à la
   réapparition par exemple).
3. **Point voulu** = position du personnage en X et Z, mais avec une hauteur
   fixe (relevée à l'apparition) : l'image ne bouge pas en hauteur.
4. **Nouveau personnage ?** (la `HumanoidRootPart` n'est plus la même
   qu'à l'image précédente) → le point suivi saute directement sur le point
   voulu. **Sinon** → il s'en rapproche d'une fraction :
   `pointSuivi = pointSuivi:Lerp(pointVoulu, alpha)` avec
   `alpha = 1 - math.exp(-VITESSE * dt)`.
5. `camera.CFrame = CFrame.lookAt(pointSuivi + DECALAGE, pointSuivi)`.

Les variables qui doivent **survivre d'une image à l'autre** (point suivi,
`HumanoidRootPart` suivie, hauteur) sont déclarées **hors** de la fonction,
au niveau du script.

### Une caméra par manche : organisation
**À éviter** : une seule fonction `mettreAJourCamera` remplie de
`if manche == 1 ... elseif manche == 2 ...`. Elle grossit à chaque manche,
et les variables de l'une (le point suivi de la manche 1) traînent dans les
autres.

**Approche retenue** : **deux caméras génériques** (fixe et mobile), **un
module par manche** qui choisit sa caméra et lui applique les réglages de sa
scène, et un **chef d'orchestre** qui démarre la manche en cours.
```
src/client/
├─ GestionManches.client.luau  ← chef d'orchestre : écoute la manche en cours,
│                                arrête l'ancienne, démarre la nouvelle,
│                                branche la caméra de la manche
├─ Cameras/
│  ├─ CameraMobile.luau        ← suit le personnage (Angle, Distance, ChampDeVision)
│  └─ CameraFixe.luau          ← recopie un repère (ChampDeVision)
└─ Manches/
   ├─ Manche1.luau             ← choisit CameraMobile, lui applique Manche1.ReglagesCamera
   └─ Manche2.luau             ← choisit CameraFixe, lui applique Manche2.ReglagesCamera
                                 et Manche2.RepereCamera
```
- **Caméras** : mêmes fonctions pour les deux, `configurer(attributs)`
  (valeurs par défaut, puis attributs du bon type), `demarrer()` (remise à
  zéro) et `mettreAJour(dt)` (à chaque image). La caméra fixe a en plus
  `definirRepere(part)`.
- **Manches** : `demarrer()`, `arreter()` et un champ `camera` (la caméra
  choisie). Au démarrage, la manche applique à sa caméra les **attributs**
  de l'objet `ReglagesCamera` (une `Configuration`) rangé dans sa scène, et
  les **suit en direct** (`AttributeChanged`) : modifier un attribut pendant
  un test change aussitôt la caméra.
- **Réglages dans la scène** : chaque map (`Workspace > Manche1`, `Manche2`…)
  contient un `ReglagesCamera` avec les attributs de sa caméra. Plusieurs
  manches peuvent partager une caméra avec des réglages différents. Sans
  l'objet, la caméra garde ses valeurs par défaut et un avertissement
  s'affiche dans la **Sortie**.
- **Code volontairement simple** : chaque manche cherche ses objets avec
  `FindFirstChild` au moment où elle démarre, sans attendre. Les objets
  doivent donc déjà être chez le client : avec `StreamingEnabled` coché,
  une scène loin du joueur peut manquer (voir « Caméra fixe : placer un
  repère »). Le code de recherche est répété dans chaque manche plutôt que
  rangé dans un module commun : plus facile à lire pour commencer.
- Changer de caméra = `RunService:UnbindFromRenderStep(nom)` puis
  `BindToRenderStep(nom, priorité, nouvelleFonction)`. On ne « surcharge »
  rien : on **débranche** une fonction et on en **branche** une autre.
- La manche en cours est annoncée par le **serveur** avec un *Attribute*
  (`ReplicatedStorage:SetAttribute("Manche", 2)`) ; le chef d'orchestre
  l'écoute (`GetAttributeChangedSignal("Manche")`) et l'applique aussi au
  démarrage (la valeur peut déjà être posée quand le client arrive).

Côté Unity : un peu comme plusieurs caméras virtuelles Cinemachine, dont une
seule est active à la fois.

**Où est gérée la manche en cours ?** Dans le code serveur, pas dans la
scène : `src/server/Manches.server.luau` (temporaire, constante
`MANCHE_DE_TEST`) fait `ReplicatedStorage:SetAttribute("Manche", ...)` au
lancement. L'attribut n'existe donc **que pendant un test** : en mode
édition, `ReplicatedStorage` n'en a pas (ne pas l'ajouter à la main : Rojo
gère ce service). Plus tard, le script du déroulement de la partie passera
l'attribut de 1 à 4.

Pour le voir ou le changer **pendant un test** : Explorateur →
`ReplicatedStorage` → **Propriétés** → section **Attributs** → `Manche`.
Passer d'abord en **vue serveur** (onglet **Test**, bouton Client / Serveur)
puis modifier la valeur : le serveur la transmet aux clients et la caméra
change aussitôt. Modifiée en vue client, la valeur ne change que chez ce
client (le serveur ne le sait pas).

### Le `CFrame` en détail
Un `CFrame` (*Coordinate Frame*) = **une position + une orientation**. C'est
l'équivalent du couple `position` + `rotation` d'un `Transform` Unity.

| Ce qu'on lit | Ce que c'est |
|---|---|
| `cf.Position` | Le point (un `Vector3`) |
| `cf.LookVector` | La direction vers l'**avant** (face `Front` d'une Part, axe `-Z`) |
| `cf.RightVector` / `cf.UpVector` | La droite (`+X`) et le haut (`+Y`) de l'objet |

Une caméra regarde **toujours selon son `LookVector`** (son avant). Donc
`camera.CFrame = repere.CFrame` place la caméra **à la position du repère** et
la fait regarder **dans la direction de sa face avant**. Côté Unity :
`camera.transform.SetPositionAndRotation(repere.position, repere.rotation)`.

Différence avec Unity : l'avant d'un objet Roblox est son axe **`-Z`** (dans
Unity, `+Z`).

Construire un `CFrame` :
- `CFrame.new(position)` : une position, orientation par défaut ;
- `CFrame.lookAt(depuis, vers)` : placé en `depuis`, l'avant tourné vers
  `vers` (caméra de la manche 1).

Repère tourné à la main dans Studio : repérer sa face avant en lui ajoutant un
`Decal` (face `Front` par défaut), ou utiliser la barre de commandes (section
suivante), qui donne directement la bonne orientation.

### Caméra fixe : placer un repère dans la scène
Plutôt que calculer la position par trigonométrie, **poser la caméra à la
main dans Studio** :
1. Créer une `Part` dans le modèle de la map (par exemple `Manche2`), la
   nommer `RepereCamera`. Propriétés : `Anchored` coché, `CanCollide`,
   `CanTouch`, `CanQuery` décochés, `Transparency` à 1.
2. Placer la vue de Studio exactement comme la caméra du jeu doit voir la
   scène, puis copier cette vue sur la Part avec la **barre de commandes**
   (onglet **Affichage** → **Barre de commandes**, *View → Command Bar*) :
   ```lua
   workspace.Manche2.RepereCamera.CFrame = workspace.CurrentCamera.CFrame
   ```
   La barre de commandes exécute du Luau **en mode édition**, sur la scène.
3. Dans le script : `camera.CFrame = repere.CFrame`. Le champ de vision peut
   être un *Attribute* du repère (`ChampDeVision`).

**Caméra « au ras du sol »** : le repère donne la **position et**
l'orientation. Une Part créée avec `+` est posée **au sol** : la tourner ne
la monte pas, la caméra reste à sa hauteur. Il faut aussi la **monter**
(`Position`, 2ᵉ nombre) et la **reculer**, puis l'incliner vers le bas.

**Repère non ancré** : sans `Anchored` coché, la Part est soumise à la
**physique** dès le lancement du test : elle tombe, rebondit, roule… et la
caméra, qui recopie son `CFrame` à chaque image, tombe avec elle. Avec
`CanCollide` décoché en plus, elle traverse le sol, tombe dans le vide et
Roblox la détruit (sous `Workspace.FallenPartsDestroyHeight`, -500 par
défaut) : la caméra affiche alors « introuvable ». Toujours **ancrer** un
repère, un décor ou un sol.

Régler l'orientation à la main : **Propriétés** → `Orientation` (degrés,
`X, Y, Z`). L'avant d'une Part est son axe `-Z` ; `Orientation = -50, 0, 0`
l'incline de **50° vers le bas** en regardant vers le nord (`-Z`) ; le 2ᵉ
nombre la fait pivoter à l'horizontale (`180` = regarder vers le sud).
Outil **Tourner** : `Ctrl+4`, anneaux de couleur.

Précisions pas à pas :
- **Créer le modèle de la map** : sélectionner les objets de la scène
  (`Ctrl` + clic dans l'Explorateur), `Ctrl+G` pour les grouper en `Model`,
  `F2` pour le renommer `Manche2`. Pas encore de scène : Explorateur →
  survoler `Workspace` → `+` → `Model`.
- **Créer la Part** : survoler `Manche2` → `+` → taper `Part` → `Entrée` ;
  `F2` → `RepereCamera`. Taille conseillée `1, 1, 1`, `CastShadow` décoché.
  Garder `Transparency` à 0,5 le temps de la placer, puis 1.
- **Même champ de vision que le jeu** : la vue de Studio est à 70°, la
  caméra du jeu à 50° : le cadrage serait plus serré en jeu. Avant de cadrer,
  taper dans la barre de commandes `workspace.CurrentCamera.FieldOfView = 50`
  (ou mettre l'attribut `ChampDeVision` du repère à 70).
- **Naviguer dans la vue** : partie 8 (clic droit maintenu, `ZQSD`, molette,
  `F` pour centrer sur l'objet sélectionné).

Le repère doit être visible du client : dans `Workspace` (ou
`ReplicatedStorage`), **pas** dans `ServerStorage`. Si la map est un jour
clonée depuis `ServerStorage`, le repère voyage avec elle.

⚠️ **Streaming** : si `Workspace.StreamingEnabled` est coché (réglage par
défaut des places récentes), le client ne reçoit que les parties de la map
**proches de son personnage**. Un repère, ou toute une scène, loin du joueur
peut donc ne pas exister chez lui. Pistes : ranger le repère dans un `Model`
dont la propriété `ModelStreamingMode` vaut `Persistent` (toujours envoyé),
et faire apparaître les joueurs dans la scène de la manche (c'est le cas en
vrai jeu). Pour un test rapide, décocher `StreamingEnabled`.

**Symptôme typique du streaming** : côté client, le `Model` de la map est
là, ses objets non physiques aussi (`Configuration`), mais **ses Parts
manquent** (`RepereCamera` introuvable), alors qu'elles sont bien dans la
scène en mode édition. Le client reçoit les Parts **progressivement après
son arrivée** : un script qui cherche une Part dès son démarrage passe
souvent avant elle, même proche du joueur. Solutions : décocher
`Workspace.StreamingEnabled` (simple, adapté à de petites maps), ou attendre
la Part avec `WaitForChild("RepereCamera", 5)`.

Une caméra fixe pourrait n'être placée qu'une fois, mais la replacer à chaque
image ne coûte rien et évite qu'elle soit déplacée par erreur (réapparition,
caméra par défaut de Roblox).

### Régler une caméra depuis l'éditeur, en direct
Les réglages de design d'une caméra (angle, distance, champ de vision,
vitesse) peuvent être des **attributs d'un objet de la scène**, lus par le
script **à chaque image** :
- l'objet doit être **visible du client** (la caméra tourne chez lui) : dans
  la map de la manche (`Workspace > Manche1 > ReglagesCamera`, une
  `Configuration`), **pas** dans `ServerStorage` (organisation retenue :
  section « Une caméra par manche ») ;
- les constantes du script deviennent les **valeurs par défaut**
  (`reglages:GetAttribute("Angle") or ANGLE`), utilisées si l'attribut manque ;
- recalculer à chaque image ce qui en dépend (le décalage de la caméra) :
  quelques `sin` / `cos` par image ne coûtent rien.

**Pendant un test**, en **vue client** (la caméra est celle du client),
modifier un attribut dans **Propriétés** : la caméra change aussitôt. Les
modifications faites pendant un test sont perdues à l'arrêt : noter les
bonnes valeurs et les reporter en mode édition.

### Caméra de côté (jeu de plateforme 2D)
Roblox n'a **pas de caméra orthographique** (sans perspective). Pour un rendu
proche de la 2D : un **champ de vision faible** (`camera.FieldOfView` vers
20–30°) et une caméra **placée loin** du personnage. Même principe de script
que la caméra aérienne (mode `Scriptable`, mise à jour à chaque image), avec
un décalage **sur le côté** au lieu d'au-dessus. Le parcours doit suivre un
seul axe (par exemple `X`), et le personnage rester sur ce plan.

### Pourquoi `1 - math.exp(-VITESSE * dt)` ?
Un `alpha` fixe (par exemple `0.1`) ferait suivre la caméra plus vite à
120 images/s qu'à 30. Avec l'exponentielle, la douceur est la même quel que
soit l'ordinateur. Plus `VITESSE` est grande, plus la caméra colle au
personnage.

### Pièges
- **`recul` ne doit pas valoir 0** (angle de 90°) : une caméra pile à la
  verticale qui regarde vers le bas n'a pas de « haut » défini, l'image peut
  tourner n'importe comment.
- **Sens des touches** : Roblox déplace le personnage par rapport à la
  caméra. Avec la caméra côté `+Z`, « avancer » = aller vers `-Z` = monter
  à l'écran.
- Utiliser `FindFirstChild("HumanoidRootPart")` plutôt que
  `.HumanoidRootPart` : si la pièce n'existe pas encore, on obtient `nil`
  au lieu d'une erreur.
- `joueur.Character` peut valoir `nil` : écrire
  `local racine = personnage and personnage:FindFirstChild(...)`.
- **`attempt to index nil with 'Lerp'`** dans Output, à chaque image : le
  `pointSuivi` vaut encore `nil` (sa valeur de départ) quand on appelle
  `:Lerp` dessus. C'est le recalage à l'apparition qui lui donne sa première
  valeur : il doit passer **avant** le rapprochement doux.
- **Oublier `CameraType = Scriptable`** : la caméra de Roblox continue de
  tourner à côté de la nôtre (clic droit, molette), et le champ de vision reste
  à 70°.
- **Hauteur fixe** : si l'arène a un jour des niveaux ou des rampes, la
  caméra ne suivra pas. Il faudra alors suivre `Y` avec un lissage plus lent.

### Fichier `init.client.luau`
Tant que `src/client/init.client.luau` existe, `Client` est lui-même un
script et la caméra devient son enfant (voir partie 2). Ça fonctionne, mais
le plus propre est de supprimer ce fichier d'exemple de `rojo init` pour que
`src/client/` reste un simple dossier.

### Tester
`rojo serve` + Connect, puis `F5`. Les erreurs du script s'affichent en rouge
dans **Output**, avec le nom du fichier et la ligne.

**Rojo ne met pas à jour une partie en cours** : après avoir modifié une
constante, arrêter le test (`Shift + F5`) puis relancer `F5`.

À vérifier (tableau 1.1.3 de `3C.md`) :
- la caméra suit le personnage et reste au-dessus, en arrière ;
- `Z` (ou `W`) fait monter le personnage à l'écran ;
- clic droit, molette : rien ne bouge ;
- la caméra glisse doucement, sans saccade ;
- *Reset Character* (menu `Échap`) : la caméra se replace d'un coup, sans
  traverser la map.

### Documentation officielle
- Caméras : https://create.roblox.com/docs/workspace/cameras
- `Camera` : https://create.roblox.com/docs/reference/engine/classes/Camera
- `CFrame` : https://create.roblox.com/docs/reference/engine/datatypes/CFrame
- `RunService` : https://create.roblox.com/docs/reference/engine/classes/RunService

---

## 11. Luau : variables, portée et `RunService`

### Une variable hors des fonctions n'est pas un « attribut »
Dans `CameraMobile.luau`, `pointSuivi`, `racineSuivie`, `hauteurSol` sont
des **variables locales du script** : déclarées avec `local` au premier
niveau du fichier, elles sont visibles **partout dans le fichier**, fonctions
comprises.

| Où on déclare `local x` | Visible où ? | Durée de vie |
|---|---|---|
| Au premier niveau du fichier | Tout le fichier, fonctions comprises | Tant que le script tourne |
| Dans une fonction | Dans cette fonction seulement | Recréée à **chaque appel**, oubliée à la fin |
| Dans un bloc `if` / `for` | Dans ce bloc seulement | Le temps du bloc |

C'est pour ça que `pointSuivi` **garde sa valeur d'une image à l'autre**
(déclaré dehors), alors que `estNouveau`, `pointVoulu` ou `alpha` repartent
de zéro à chaque image (déclarés dedans). Une fonction qui utilise une
variable déclarée hors d'elle s'appelle une *closure*, et la variable une
*upvalue* (vocabulaire Lua).

**Pourquoi ce n'est pas un attribut :**
- En programmation objet, un attribut appartient à un **objet** (chaque
  objet a le sien). Ici il n'y a pas d'objet : une seule variable, partagée
  par tout le fichier.
- Dans Roblox, les **Attributes** existent, mais c'est autre chose : des
  propriétés personnalisées qu'on accroche à une instance (une Part, un
  joueur…) avec `instance:SetAttribute("Points", 3)` et
  `instance:GetAttribute("Points")`. Elles apparaissent dans la fenêtre
  *Properties* de Studio, et celles posées par le serveur sont vues par les
  clients. Utile plus tard, par exemple pour le score ou la valeur d'un
  bouton de candidature.

**Bonne habitude** : toujours `local`. Sans `local`, la variable devient
globale au script, plus lente et source de bugs.

### Régler une valeur depuis l'éditeur : les *Attributes*
Équivalent Roblox d'un champ `[SerializeField]` visible dans l'*Inspector* de
Unity : une valeur posée sur un objet de la scène, modifiable dans la fenêtre
*Properties*, que le script lit.

**Dans Studio** (c'est de la scène, pas du code) :
1. Explorer → survoler `ServerStorage` → `+` → **`Configuration`** (un
   simple conteneur de réglages). Le renommer, par exemple
   `ReglagesPersonnage`.
2. *Properties* → tout en bas, section **Attributes** → **+** (*Add
   Attribute*) : nom `VitesseMarche`, type `number`, valeur `16`.
   Noms sans espace ni accent.
3. *File → Save to Roblox*.

**Dans le script** :
```lua
local ServerStorage = game:GetService("ServerStorage")
local reglages = ServerStorage:WaitForChild("ReglagesPersonnage")

local vitesse = reglages:GetAttribute("VitesseMarche") or 16  -- 16 si l'attribut manque
```
`or 16` donne une valeur de secours si l'attribut n'existe pas (faute de
frappe, objet supprimé).

**Réglage en direct pendant un test** : écouter le changement et
réappliquer la valeur à tous les personnages :
```lua
reglages:GetAttributeChangedSignal("VitesseMarche"):Connect(function()
	-- parcourir Players:GetPlayers() et mettre à jour le Humanoid de chacun
end)
```
Pendant le test, `ServerStorage` n'est visible que côté serveur : onglet
*Test* → bouton **Client / Server** pour passer en vue serveur, puis modifier
l'attribut. Comme toute modification faite pendant un test, elle est perdue
à l'arrêt : reporter la bonne valeur en mode édition.

**Piège : le type de l'attribut.** Le type (`number`, `string`,
`boolean`…) se choisit **à la création** et ne se modifie plus ensuite. Un
`ChampDeVision` créé en `string` contient le texte `"50"`, pas le nombre 50 :
un script qui attend un nombre l'ignore ou plante. Pour corriger :
supprimer l'attribut et le recréer avec le bon type. `typeof(valeur)` dans
un `print` montre le type reçu.

**Pourquoi `ServerStorage`** : seul le serveur en a besoin, et Rojo ne le
gère pas. Ne pas poser d'attributs sur un objet synchronisé par Rojo (un
script de `src/`, le dossier `Shared`…) : Rojo pourrait les effacer à la
synchro suivante.

### Écrire un `ModuleScript`
Un module (`.luau` sans `.client` ni `.server`) ne s'exécute pas tout seul :
il **renvoie une valeur**, en général une table de fonctions, que d'autres
scripts récupèrent avec `require`.
```lua
-- CameraFixe.luau
local CameraFixe = {}

function CameraFixe.demarrer()
	-- ...
end

function CameraFixe.mettreAJour(dt)
	-- ...
end

return CameraFixe
```
```lua
-- Manche2.luau, dans le dossier Manches (à côté du dossier Cameras)
local CameraFixe = require(script.Parent.Parent.Cameras.CameraFixe)
CameraFixe.demarrer()
```
- Le module est exécuté **une seule fois**, au premier `require` ; les
  `require` suivants renvoient la même table (ses variables locales sont
  partagées).
- `require` s'exécute du côté du script qui l'appelle : un module requis par
  un `LocalScript` tourne chez le client.
- Côté Unity : une classe statique, ou un composant dont on appelle les
  méthodes.

**`FindFirstChild` et `WaitForChild` ne cherchent que les enfants
directs** : `ReplicatedStorage:FindFirstChild("Configuration")` ne voit pas
`ReplicatedStorage > Shared > Configuration`. Pour descendre, enchaîner
les niveaux comme un chemin de fichier :
`ReplicatedStorage:FindFirstChild("Shared"):FindFirstChild("Configuration")`
(ou `ReplicatedStorage.Shared.Configuration`, qui plante si un niveau
manque). `FindFirstChild(nom, true)` cherche dans **tous** les descendants
(à éviter : le résultat dépend de ce qui traîne ailleurs).

**Configuration partagée entre serveur et client** (réglée dans
l'éditeur) : une `Configuration` rangée **directement** dans
`ReplicatedStorage` (par exemple `ConfigPartie`, attribut `Manche`), lue
des deux côtés :
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local configPartie = ReplicatedStorage:WaitForChild("ConfigPartie")
local manche = configPartie:GetAttribute("Manche")
```
- Une `Configuration` **ne se charge pas avec `require`** (réservé aux
  `ModuleScript`) : on la trouve (`WaitForChild`) puis on lit ses attributs.
- Les attributs sont sur l'**objet** `ConfigPartie`, pas sur le service :
  `ReplicatedStorage:GetAttribute("Manche")` ne les voit pas.
- **Pas dans `Shared`** : ce dossier est le reflet exact de `src/shared/`,
  Rojo peut supprimer ce qu'on y crée dans Studio (partie 2).
- Le serveur peut changer la valeur pendant la partie
  (`configPartie:SetAttribute("Manche", "Manche2")`) : les clients la
  reçoivent et peuvent réagir avec `GetAttributeChangedSignal`.

**Où ranger un module selon qui l'utilise** :

| Dossier du projet | Dans Studio | Qui peut faire `require` |
|---|---|---|
| `src/client/` | `StarterPlayerScripts > Client` (copié dans chaque joueur) | Les scripts **client** |
| `src/server/` | `ServerScriptService > Server` | Les scripts **serveur** (invisible des clients) |
| `src/shared/` | `ReplicatedStorage > Shared` | **Les deux** |

Un module de `src/client/` est techniquement lisible par le serveur (via
`StarterPlayer`), mais ce n'est pas sa place : un module utile aux deux côtés
va dans `src/shared/`.

**Importer un module de `Shared`** : `require` reçoit **l'objet
`ModuleScript`** (pas un chemin de fichier comme un `import` ou un `using`).
On va le chercher dans l'arborescence de Studio :
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Script serveur : tout existe déjà au démarrage
local ConfigManche = require(ReplicatedStorage.Shared.ConfigManche)

-- Script client : Shared peut arriver juste après le démarrage du script
local ConfigManche = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigManche"))
```
Le fichier doit s'appeler `ConfigManche.luau` (sans `.client` ni `.server`),
sinon ce n'est pas un `ModuleScript` (partie 2). Le nom utilisé dans le
`require` est le nom du fichier sans l'extension.

**Module partagé entre serveur et client** : un module de `src/shared/`
(→ `ReplicatedStorage > Shared`) peut être chargé par les deux côtés :
`require(game:GetService("ReplicatedStorage").Shared.Manches)`. Idéal pour
ce qui doit être **identique** des deux côtés : noms (`"Manche"`, liste des
manches), valeurs de règles, petites fonctions (`obtenir()`,
`quandElleChange(fonction)`).

⚠️ Le **code** est partagé, pas la **mémoire** : le serveur et chaque client
exécutent **chacun leur copie** du module. Une variable modifiée dans le
module côté serveur ne change pas chez les clients. Une valeur qui doit
circuler (la manche en cours) passe par quelque chose de **répliqué** : un
attribut posé par le serveur sur `ReplicatedStorage`. Le module partagé sert
alors à lire et écrire cet attribut toujours de la même façon. Côté Unity :
une classe statique compilée dans le serveur **et** dans le client, chacun
avec sa mémoire.

**Une variable « publique » dans un module** : tout ce qu'on range dans la
table renvoyée par le module (`ConfigManche.manche = ...`) est lisible et
modifiable par tous les scripts qui font `require`. Le module n'est exécuté
qu'**une fois par côté** : tous les `require` d'un même côté reçoivent **la
même table**, donc une valeur posée par un script est vue par les autres.
Côté Unity : un champ `public static`.
```lua
local ConfigManche = {}

ConfigManche.configuration = nil   -- l'objet Configuration (ReplicatedStorage)
ConfigManche.manche = nil          -- le Model de la manche en cours (Workspace)

function ConfigManche.chargerConfiguration(nomConfig)
	local configuration = ConfigManche.attendreConfiguration()
	local manche, erreur = ConfigManche.getManche(configuration)
	-- ... (vérifications)
	ConfigManche.configuration = configuration   -- mémorisés pour les autres scripts
	ConfigManche.manche = manche
	-- ...
end

return ConfigManche
```
Dans un autre script : `print(ConfigManche.manche.Name)`.

⚠️ Pièges :
- Ce **n'est pas un attribut Roblox** (`SetAttribute`) : c'est une case
  d'une table Luau, invisible dans la fenêtre Propriétés.
- **Un exemplaire par côté** : la valeur posée côté serveur n'existe pas chez
  les clients, et inversement. Chaque côté remplit la sienne.
- **`nil` tant que personne ne l'a remplie** : lire `ConfigManche.manche`
  avant l'appel à `chargerConfiguration` donne `nil`. Une fonction qui
  remplit la valeur la première fois puis la renvoie (« cache ») évite ce
  piège :
  ```lua
  function ConfigManche.obtenirManche()
  	if ConfigManche.manche == nil then
  		-- la chercher et la mémoriser
  	end
  	return ConfigManche.manche
  end
  ```
- **Ne pas la recopier trop tôt** : `local manche = ConfigManche.manche` en
  haut d'un script copie la valeur du moment (souvent `nil`) ; écrire
  `ConfigManche.manche` au moment où on s'en sert.
- **Photo à un instant** : si la manche change en cours de partie (attribut
  `Manche` modifié), la valeur mémorisée devient fausse. Il faudra alors la
  remettre à jour avec `GetAttributeChangedSignal("Manche")`.
- Éviter les `WaitForChild` sans délai **au premier niveau** du module (hors
  fonction) : ils s'exécutent pendant le `require` et bloquent le script qui
  charge le module.

**Les caméras vues comme des classes** : `CameraMobile` et
`CameraFixe` sont deux modules qui exposent **les mêmes fonctions**
(`configurer`, `demarrer`, `mettreAJour`), comme deux classes qui implémentent la même
interface en C# (`ICamera`). Chaque manche choisit l'une des deux et la
configure ; le chef d'orchestre ne connaît que l'interface et branche la
fonction `mettreAJour` de la caméra de la manche. C'est le patron de conception *Strategy*. Nuance : un module
n'existe qu'en **un seul exemplaire** (pas de `new`), ce qui suffit ici,
puisqu'un joueur n'a qu'une caméra. De vraies classes à plusieurs instances
existent en Luau (avec `setmetatable`), à voir le jour où on en aura besoin.

**Cette interface n'est écrite nulle part par défaut** : c'est une
**convention** (on parle de *duck typing* : « si ça a `configurer`,
`demarrer` et `mettreAJour`, c'est une caméra »). Rien ne vérifie qu'un module la respecte ;
une fonction oubliée ne se remarque qu'à l'exécution
(`attempt to call a nil value`).

On peut l'écrire avec les **types de Luau** (vérification facultative, faite
par l'éditeur, sans effet à l'exécution) :
```lua
--!strict
type Camera = {
	configurer: (attributs: { [string]: any }) -> (),
	demarrer: () -> (),
	mettreAJour: (dt: number) -> (),
}

local cameras: { Camera } = {
	require(script.Parent.Modules.Cameras.CameraMobile),
	require(script.Parent.Modules.Cameras.CameraFixe),
}
```
- `--!strict` en **première ligne** active la vérification stricte du
  fichier (`--!nonstrict` par défaut).
- Un module qui ne respecte pas le type est souligné dans l'éditeur de
  scripts de Studio et listé dans la fenêtre **Analyse de script** (onglet
  **Affichage**, *Script Analysis*). Un éditeur externe le fait aussi avec
  l'extension *Luau Language Server* (avec Rojo, elle a besoin d'un fichier
  `sourcemap.json`).
- Pour partager un type entre fichiers : `export type` dans un module, puis
  `local Types = require(...)` et `Types.Camera`.

### Typer les variables
Oui : Luau a des **types facultatifs**, ajoutés après un `:`. Comme en
TypeScript, ils servent à **l'éditeur** (soulignements, autocomplétion,
fenêtre **Analyse de script**) et n'ont **aucun effet à l'exécution** : un
code mal typé tourne quand même. Côté Unity, c'est le contraire : en C#, les
types sont obligatoires et vérifiés à la compilation.

```lua
--!strict

local vitesse: number = 16
local nomManche: string = "Manche2"
local actif: boolean = false
local repere: Part? = nil                 -- `?` : Part ou nil

local actions: { string } = { "Asseoir", "Danser" }      -- liste
local points: { [string]: number } = {}                  -- dictionnaire nom -> nombre
local reglage: { Angle: number, Distance: number } = { Angle = 60, Distance = 55 }

type TypeCamera = "Fixe" | "Mobile"       -- seulement ces deux textes
local typeCamera: TypeCamera = "Fixe"

local function lireAutorisation(reglages: Instance, nom: string): boolean
	return reglages:GetAttribute(nom) ~= false
end

-- WaitForChild renvoie un Instance quelconque : `::` précise ce qu'on attend
local humanoid = personnage:WaitForChild("Humanoid") :: Humanoid
```

| Écriture | Sens | Côté C# |
|---|---|---|
| `number`, `string`, `boolean` | Types de base (un seul type de nombre) | `float` / `int`, `string`, `bool` |
| `Part`, `Humanoid`, `Player`, `Vector3`, `CFrame` | Les classes et types de Roblox | `Transform`, `Rigidbody`… |
| `T?` | `T` ou `nil` | `T?` (nullable) |
| `{ T }` | Liste de `T` | `List<T>` |
| `{ [K]: V }` | Dictionnaire | `Dictionary<K, V>` |
| `A \| B` | L'un ou l'autre | — |
| `(a: number) -> string` | Type d'une fonction | `Func<float, string>` |
| `valeur :: T` | « Fais-moi confiance, c'est un `T` » | `(T)valeur` |
| `any` | N'importe quoi, plus de vérification | `object` / `dynamic` |
| `type Nom = ...` | Donner un nom à un type | `using Nom = ...` |

**`:` (annotation) et `type` (alias) : deux choses différentes**
- **`local x: T = ...`** : le `:` **annote** la variable, il dit « `x` est un
  `T` ». Rien n'est créé.
- **`type Nom = ...`** : **crée un nom** pour un type (un alias), qu'on peut
  ensuite utiliser dans les annotations. Côté C# : `using Nom = ...`.

Dans `local Players: Players = game:GetService("Players")`, il n'y a **pas**
d'instruction `type` : le `Players` après le `:` est un **type fourni par
Roblox** (chaque classe du moteur, `Players`, `Part`, `Humanoid`, est aussi un
type), le `Players` à gauche est le nom de la variable.

Les noms de **types** et les noms de **variables** vivent dans **deux espaces
séparés** : un même mot peut désigner les deux sans conflit. D'où
`type CameraFixe = CameraFixe.CameraFixe` : à gauche, le nouveau **type**
`CameraFixe` ; à droite, le type `CameraFixe` **exporté par le module**, lui-même
rangé dans la **variable** `CameraFixe` (le résultat du `require`).

**Le mode de vérification**, en première ligne du fichier :
- `--!nonstrict` (par défaut) : ne signale que les erreurs évidentes ;
- `--!strict` : vérifie tout, déduit les types non écrits ; conseillé
  une fois à l'aise ;
- `--!nocheck` : aucune vérification.

Les types non écrits sont **déduits** : `local vitesse = 16` est déjà un
`number`. On écrit surtout les types des **paramètres de fonctions** et des
variables qui commencent à `nil`.

**Où voir les erreurs** : soulignées dans l'éditeur de scripts de Studio,
et listées dans **Affichage → Analyse de script (Script Analysis)**, y compris
pour les scripts synchronisés par Rojo. Dans un éditeur externe : extension
*Luau Language Server* (avec un `sourcemap.json`, généré par
`rojo sourcemap`).

À ne pas confondre : à l'exécution, `typeof(valeur)` donne le type réel
(`"number"`, `"Instance"`, `"Vector3"`…) et `objet:IsA("Part")` la classe d'un
objet Roblox.

### Le type d'une « classe » faite dans un module
Luau n'a pas de mot-clé `class` : une « classe » est une **table**, et son
type est **déduit de sa forme** (ses champs et leurs types), sans nom. C'est
un typage *structurel* : deux tables de même forme ont le même type. Côté
C#, c'est l'inverse (typage par nom : une classe = un type).

**Module « singleton »** (une seule table, comme `CameraFixe`) : le type est
déduit tout seul. Pour l'utiliser ailleurs, `typeof` (version « types ») :
```lua
local CameraFixe = require(script.Parent.Modules.Cameras.CameraFixe)
type TypeCameraFixe = typeof(CameraFixe)   -- { configurer: (...) -> (), demarrer: () -> (), ... }
```

**Classe à plusieurs exemplaires** (`new`, métatable, `self`) : on **nomme**
le type d'un exemplaire avec `export type`, pour l'utiliser dans les
signatures et dans les autres fichiers :
```lua
--!strict
local Compteur = {}
Compteur.__index = Compteur

-- Le type d'un exemplaire : ses champs + les méthodes de Compteur
export type Compteur = typeof(setmetatable({} :: { valeur: number }, Compteur))

function Compteur.new(depart: number): Compteur
	return setmetatable({ valeur = depart }, Compteur)
end

function Compteur.incrementer(self: Compteur)
	self.valeur += 1
end

return Compteur
```
```lua
-- Dans un autre fichier
local Compteur = require(script.Parent.Compteur)

local score: Compteur.Compteur = Compteur.new(0)   -- le type exporté s'écrit Module.NomDuType
score:incrementer()
```
Vérifié avec luau-lsp en `--!strict` : `score.valeur = "texte"` et
`score.valeu` (faute de frappe) sont signalés.

- `setmetatable(exemplaire, Compteur)` + `__index` : quand un champ manque
  dans l'exemplaire (`score:incrementer`), Luau le cherche dans `Compteur`.
  C'est ce qui fait de `Compteur` la « classe » (côté C# : les méthodes
  d'une classe, partagées par toutes les instances).
- `export type` : visible par les fichiers qui font `require` ; un simple
  `type` reste privé au module.
- À l'exécution, `typeof(score)` renvoie juste `"table"` : le nom
  `Compteur` n'existe que pour l'éditeur.

### De l'héritage en Luau ?
**Pas de mot-clé** (`class Chien : Animal` n'existe pas), mais on l'obtient
avec les métatables : la classe enfant a pour métatable la classe parent.
Quand un champ manque, Luau remonte la chaîne : exemplaire → classe enfant →
classe parent.
```lua
local Camera = {}
Camera.__index = Camera

function Camera.new(champDeVision)
	local self = setmetatable({}, Camera)
	self.champDeVision = champDeVision
	return self
end

function Camera.decrire(self)
	return `Caméra, champ de vision {self.champDeVision}°`
end

-- CameraMobile hérite de Camera
local CameraMobile = setmetatable({}, Camera)
CameraMobile.__index = CameraMobile

function CameraMobile.new(champDeVision, distance)
	local self = Camera.new(champDeVision)      -- constructeur parent (base(...) en C#)
	self.distance = distance
	return setmetatable(self, CameraMobile)     -- l'exemplaire devient une CameraMobile
end

function CameraMobile.decrire(self)             -- redéfinition (override)
	return Camera.decrire(self) .. `, distance {self.distance}`   -- base.Decrire()
end

print(CameraMobile.new(50, 55):decrire())
-- Caméra, champ de vision 50°, distance 55
```

| C# | Luau |
|---|---|
| `class CameraMobile : Camera` | `setmetatable(CameraMobile, Camera)` (ici `setmetatable({}, Camera)`) |
| `: base(champDeVision)` | `Camera.new(champDeVision)` puis `setmetatable(self, CameraMobile)` |
| `override` | Redéfinir la fonction dans la classe enfant |
| `base.Decrire()` | `Camera.decrire(self)` (appel explicite, avec `self`) |
| `virtual` / `abstract` | Rien : toute fonction peut être redéfinie, rien n'oblige à le faire |

**Les classes Roblox, elles, ont un vrai héritage** (défini par le moteur) :
`Part` → `BasePart` → `PVInstance` → `Instance`. C'est pour ça que
`part:IsA("BasePart")` est vrai et que les fiches de `rbx_lookup` affichent
« défini sur X, hérité ».

**Conseil** : dans Roblox on s'en sert peu. On préfère des modules qui
exposent **les mêmes fonctions** (une interface, comme `CameraFixe` et
`CameraMobile`, typée par `Types.Camera`) ou la **composition** (un objet qui
en contient un autre). L'héritage en chaîne se type mal avec le nouveau
solveur de types et rend le code plus dur à suivre. Côté Unity, c'est le même
conseil : des composants plutôt qu'une grande hiérarchie de classes.

### Typer un module singleton (récapitulatif)
Choix retenu pour le projet : **rester en modules singletons**. Pour typer un
module et les variables qui le reçoivent :

**1. Typer les fonctions du module** (paramètres et retours) : c'est ce qui
donne au module un type précis.
```lua
--!strict
-- src/shared/ConfigManche.luau
function ConfigManche.getConfiguration(): Instance
	...
end

function ConfigManche.getManche(): (Instance?, string?)
	...
end
```

**2a. Si l'utilisateur fait le `require`** : rien d'autre à écrire, le type
vient avec. Pour le nommer : `typeof(ConfigManche)`.
```lua
local ConfigManche = require(ReplicatedStorage.Shared.ConfigManche)
local config: typeof(ConfigManche) = ConfigManche
```

**2b. Si le module est reçu par injection** (pas de `require`) : décrire son
**interface** dans `src/shared/Types.luau`…
```lua
--!strict
export type ConfigManche = {
	getConfiguration: () -> Instance,
	getManche: () -> (Instance?, string?),
	chargerConfiguration: (nomConfig: string) -> ({ [string]: any }?, any),
}
return {}
```
… **vérifier dans le module** qu'il respecte bien cette interface, avec une
variable typée à la fin :
```lua
local moduleType: Types.ConfigManche = ConfigManche   -- erreur si une fonction manque ou diffère
return moduleType
```
… puis typer le paramètre qui le reçoit :
```lua
function ReglagesPersonnage.demarrer(dependances: { ConfigManche: Types.ConfigManche })
	local manche = dependances.ConfigManche.getManche()
	print(manche.Name)   -- signalé : manche peut valoir nil
end
```
Testé avec luau-lsp en `--!strict` : une fonction manquante dans le module,
une faute de frappe (`getConfigurations`), un mauvais argument (`42` au lieu
d'un texte) et l'oubli du cas `nil` sont tous signalés.

**Variante : le type défini dans le module lui-même**, sans fichier `Types`.
Les signatures sont déjà écrites sur les fonctions : `typeof` en fait un type,
sans rien recopier.
```lua
--!strict
-- src/shared/ConfigManche.luau
local ConfigManche = {}

function ConfigManche.getConfiguration(): Instance ... end
function ConfigManche.getManche(): (Instance?, string?) ... end

export type ConfigManche = typeof(ConfigManche)   -- à la fin, après toutes les fonctions

return ConfigManche
```
```lua
-- Le module qui le reçoit par injection
local ConfigManche = require(ReplicatedStorage.Shared.ConfigManche)
type ConfigManche = ConfigManche.ConfigManche

function ReglagesPersonnage.demarrer(dependances: { ConfigManche: ConfigManche })
	...
end
```
Testé avec luau-lsp : mêmes erreurs signalées qu'avec `Types.luau`.

| | Type dans le module (`typeof`) | Interface dans `Types.luau` |
|---|---|---|
| Écrit | Une seule fois (les signatures des fonctions) | Deux fois (fonctions + interface), vérifiées par la variable typée |
| Pour s'en servir | `require` du module, même juste pour le type | `require` de `Types`, qui ne charge rien |
| Risque | `require` croisés si deux modules se typent l'un l'autre | Aucun |

**Exemple dans le projet** : `src/client/Modules/Cameras/CameraFixe.luau` et
`CameraMobile.luau` (en `--!strict`, signatures typées,
`export type CameraFixe = typeof(CameraFixe)` à la fin), utilisés dans
`src/client/GestionnaireJeu.client.luau` :
```lua
type CameraFixe = CameraFixe.CameraFixe
type CameraMobile = CameraMobile.CameraMobile

local cameraChoisie: CameraFixe | CameraMobile   -- l'une ou l'autre
...
cameraChoisie.configurer(reglages)               -- accepté : les deux ont configurer
```
- La ligne `type CameraFixe = CameraFixe.CameraFixe` n'est qu'un
  **raccourci** : le type est déclaré **dans le module** (`export type`), et
  on peut s'en servir directement sans alias :
  `local cameraChoisie: CameraFixe.CameraFixe | CameraMobile.CameraMobile`.
  Il n'existe pas de type « global » visible partout sans `require` : un
  type n'est connu que du fichier qui le déclare et de ceux qui chargent ce
  fichier.
- **`local CameraFixeVar: CameraFixe = require(...)` en une ligne ?** Pas
  tel quel : le type `CameraFixe` n'est connu qu'**après** le `require`
  (c'est le module qui le déclare), donc il ne peut pas servir à annoter la
  variable qui reçoit ce `require`. Deux solutions :
  1. **Ne pas annoter** : `local CameraFixe = require(...)` a **déjà** le bon
     type, déduit du module (visible en survolant la variable dans
     l'éditeur).
  2. **Décrire l'interface dans `Types.luau`** (déjà chargé) et annoter avec :
     ```lua
     -- src/shared/Types.luau
     export type Camera = {
     	configurer: (attributs: { [string]: any }) -> (),
     	demarrer: () -> (),
     	mettreAJour: (dt: number) -> (),
     }
     export type CameraFixe = Camera & {                 -- Camera, plus definirRepere
     	definirRepere: (nouveauRepere: BasePart) -> (),
     }
     ```
     ```lua
     local Types = require(ReplicatedStorage.Shared.Types)
     local CameraFixe: Types.CameraFixe = require(script.Parent.Modules.Cameras.CameraFixe)
     ```
     Testé avec luau-lsp : si le module oublie une fonction de l'interface,
     la ligne du `require` est signalée. L'annotation **vérifie** donc que le
     module respecte l'interface (côté C# : `ICamera camera = new
     CameraFixe()`). `A & B` (intersection) : les champs de `A` **et** ceux de
     `B`.
- **`A | B`** (union) : la variable contient l'un **ou** l'autre. On peut
  appeler ce que **les deux** ont en commun (`configurer`, `demarrer`,
  `mettreAJour`), pas ce qui n'appartient qu'à un seul (`definirRepere`,
  appelé avant, sur `CameraFixe` directement).
- **`objet:IsA("BasePart")`** dans un `if` **affine le type** : après le test,
  luau-lsp sait que `objet` est une `BasePart` (et plus seulement une
  `Instance`), donc il accepte `definirRepere(objet)` et `objet.Position`.
- Passer un fichier en `--!strict` fait apparaître ce qui n'était pas sûr :
  dans `CameraMobile`, `pointSuivi` pouvait valoir `nil` au moment du
  `:Lerp`, et `FindFirstChild` renvoie une `Instance`, pas une `BasePart`.

Le `require` « pour le type » exécute le module : sans danger s'il respecte
la règle « rien d'actif au `require` ». Pour le projet, la variante
`typeof` suffit ; `Types.luau` sert quand deux modules doivent se connaître
mutuellement, ou pour une interface commune à plusieurs modules
(`Types.Camera` pour `CameraFixe` et `CameraMobile`).

⚠️ `return ConfigManche :: Types.ConfigManche` (conversion avec `::`) ne
vérifie **pas** que le module est complet : une fonction oubliée passe sans
message. Utiliser la variable typée.

### Passer les modules en classes ?
Ça marche (un module peut renvoyer une classe avec `new`), mais ce n'est utile
que là où **plusieurs exemplaires** existent en même temps, chacun avec son
état.

| Garder un module singleton | Passer en classe (`new`) |
|---|---|
| Il n'en existe **qu'un par côté** : `ConfigManche`, `Constantes`, l'interface du joueur (`GestionGUI`), le gestionnaire de jeu | Il en existe **un par joueur ou par objet** : un candidat côté serveur (score, recharge du dash), une auto-tamponneuse (manche 4), plus tard la RH |
| L'état vit dans des variables locales du module | L'état vit dans `self`, propre à chaque exemplaire |

Cas intermédiaire, **les caméras** : un seul joueur, une seule caméra active,
donc le singleton suffit. En classe, on gagnerait un cycle de vie plus
simple : créer une caméra neuve à chaque manche (`CameraFixe.new(repere,
reglages)`) au lieu de remettre à zéro l'ancienne (`configurer`, `demarrer`).

**Pièges en passant aux classes**
- **`:` et `.`** : `camera:mettreAJour(dt)` passe `camera` comme `self` ;
  `camera.mettreAJour(dt)` ne le passe pas (`self` vaut `dt`, et tout casse).
- **Une méthode donnée en fonction perd son `self`** :
  `RunService:BindToRenderStep(nom, priorite, camera.mettreAJour)` appellera
  `mettreAJour(dt)` sans `self`. Envelopper dans une fonction :
  ```lua
  RunService:BindToRenderStep(nom, priorite, function(dt)
  	camera:mettreAJour(dt)
  end)
  ```
  (Même chose pour `:Connect`.)
- **Nettoyer** : un exemplaire qui branche des événements doit les
  débrancher quand on n'en veut plus (une méthode `detruire()` qui fait
  `connexion:Disconnect()`), sinon l'ancien continue de tourner.

### Une classe singleton hors d'un module ?
**Une classe peut s'écrire dans n'importe quel script**, pas seulement dans
un `ModuleScript` : c'est une table locale avec une métatable. Pour qu'il
n'en existe **qu'un exemplaire**, on ne donne pas de `new` public, seulement
une fonction qui crée l'exemplaire **la première fois** puis renvoie
toujours le même (côté Unity : `public static Score Instance`).
```lua
-- Dans un Script ou un LocalScript
local Score = {}
Score.__index = Score

local exemplaireUnique = nil

function Score.obtenir()
	if exemplaireUnique == nil then
		exemplaireUnique = setmetatable({ points = 0 }, Score)
	end
	return exemplaireUnique
end

function Score.ajouter(self, n)
	self.points += n
end

Score.obtenir():ajouter(1)
print(Score.obtenir().points)   -- 1 : c'est toujours le même exemplaire
```
**La limite** : une table locale n'est visible **que dans ce script**. Un
autre script ne peut pas y accéder (il n'y a pas de `require` d'un `Script`).
Deux façons de la partager :
- **La passer en paramètre** aux modules qui en ont besoin (injection de
  dépendances, voir plus haut) : avec un seul `Script` et un seul
  `LocalScript`, c'est naturel.
- **En faire un `ModuleScript`** : un module est **déjà un singleton**,
  exécuté une fois par côté, et tous les `require` reçoivent la même table.
  C'est la façon habituelle dans Roblox.

À éviter : la ranger dans `_G` ou `shared` (tables globales partagées entre
scripts) : pas d'ordre de chargement garanti, pas de types, et la règle
selene `global_usage` le signale.

### Partager les types entre modules : un module `Types`
Un type n'existe que dans son fichier ; pour le voir ailleurs, il faut
`export type` **et** un `require` du fichier qui le définit. Il n'y a pas
d'`import` « types seulement » en Luau. Problème avec l'injection de
dépendances (les modules ne font plus de `require`) ou les `require` croisés.

Solution courante : **un module qui ne contient que des types**,
`src/shared/Types.luau`. Il ne charge rien, ne fait rien, et chaque module
peut le charger sans risque de boucle. Côté C# : un fichier d'interfaces
(`ICompteur`, `ICamera`).
```lua
--!strict
-- src/shared/Types.luau : uniquement des types
export type Compteur = {
	valeur: number,
	incrementer: (self: Compteur) -> (),
}

export type Camera = {
	configurer: (attributs: { [string]: any }) -> (),
	demarrer: () -> (),
	mettreAJour: (dt: number) -> (),
}

return {}
```
La classe annonce qu'elle fournit ce type :
```lua
--!strict
local Types = require(game:GetService("ReplicatedStorage").Shared.Types)

local Compteur = {}
Compteur.__index = Compteur

function Compteur.new(depart: number): Types.Compteur
	local self = setmetatable({ valeur = depart }, Compteur)
	return self :: any   -- voir la remarque ci-dessous
end

function Compteur.incrementer(self: Types.Compteur)
	self.valeur += 1
end

return Compteur
```
Et n'importe quel module, même sans charger `Compteur`, peut typer un
paramètre reçu par injection :
```lua
local function utiliser(compteur: Types.Compteur)
	compteur:incrementer()
end
```
Vérifié avec luau-lsp en `--!strict` : `compteur.valeur = "texte"` et
`compteur.valeu` sont signalés dans le module qui ne fait que recevoir le
compteur.

- **Le `:: any` dans `new`** : sans lui, le nouveau solveur de types refuse
  la conversion (pour lui, les méthodes venues de la métatable sont en
  lecture seule, alors que le type décrit un champ modifiable). Autre
  écriture, sans conversion : `read incrementer: (self: Compteur) -> ()`
  dans le type (syntaxe récente du nouveau solveur, à tester dans Studio).
- Le type décrit **ce qu'on promet** ; rien ne vérifie automatiquement que la
  classe le respecte (ajouter une méthode au type sans l'écrire dans la
  classe ne sera vu qu'à l'appel).

### Vrai ou faux en Luau : `0` est vrai
En Luau, **seuls `false` et `nil` sont faux**. Tout le reste est vrai, y
compris **`0`** et le texte vide `""` (différent de C#, où `if (0)` ne compile
pas, et de JavaScript, où `0` est faux).
```lua
if 0 then print("affiché !") end           -- 0 est vrai
local actif = reglages:GetAttribute("UtiliserDash")
if actif then ... end                      -- vrai aussi si l'attribut vaut 0
if actif == true then ... end              -- vrai seulement pour la case cochée
```
Pour un réglage oui / non, créer l'attribut en **booléen** (case à cocher)
et tester `== true`. Un attribut créé en nombre (`1` / `0`) serait toujours
« vrai » avec un simple `if`.

Et `if x ~= nil and x then` s'écrit simplement `if x then` : `nil` est déjà
faux.

### Regrouper les constantes dans un seul module
Un `const` (ou un `local`) n'existe que dans son fichier : les mêmes noms
finissent recopiés partout (`"Configuration"`, `"Manche"`…), parfois sous des
noms de variables différents, et une faute de frappe dans l'un des fichiers
ne se voit pas. Solution : **un module de constantes**, dans `src/shared/`
pour que le serveur et le client le lisent. Côté Unity : une classe
`static class Constantes` avec des `const string`.

```lua
-- src/shared/Constantes.luau
local Constantes = {
	Configuration = table.freeze({
		Nom = "Configuration",
		AttributManche = "Manche",
	}),
	Camera = table.freeze({
		Reglages = "ReglagesCamera",
		Repere = "RepereCamera",
		AttributType = "Type",
		TypeFixe = "Fixe",
		TypeMobile = "Mobile",
	}),
	Personnage = table.freeze({
		Reglages = "ReglagesPersonnage",
		VitesseMarche = "VitesseMarche",
		HauteurSaut = "HauteurSaut",
		DirectionGaucheDroite = "DirectionGaucheDroite",
		DirectionAvantArriere = "DirectionAvantArriere",
	}),
}

return table.freeze(Constantes)
```
Utilisation :
```lua
local Constantes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constantes"))

local configuration = ReplicatedStorage:FindFirstChild(Constantes.Configuration.Nom)
local manche = configuration:GetAttribute(Constantes.Configuration.AttributManche)
```
- **`table.freeze`** rend la table **en lecture seule** : une écriture
  (`Constantes.Camera.TypeFixe = "x"`) provoque une erreur. Il ne gèle
  **qu'un niveau** : d'où un `table.freeze` sur chaque sous-table.
- **Faute de frappe** : `Constantes.Camera.Repre` vaut `nil` sans erreur à
  l'exécution, mais en `--!strict` l'éditeur la souligne (la clé n'existe
  pas dans la table).
- **Raccourci** dans un fichier qui s'en sert beaucoup :
  `local CAMERA = Constantes.Camera`, puis `CAMERA.Repere`.
- **Quoi y mettre** : les **noms partagés entre plusieurs fichiers**,
  surtout ceux des objets et attributs de la scène (ils doivent être
  identiques dans Studio et dans le code). Les réglages propres à un seul
  module (valeurs par défaut d'une caméra, `VITESSE` de lissage) peuvent
  rester dans ce module.
- `src/shared/` est **lisible par les joueurs** : rien de secret dedans. Des
  constantes réservées au serveur iraient dans un module de `src/server/`.

### Un seul `Script`, un seul `LocalScript`, le reste en modules
Organisation courante dans les jeux Roblox (« single script
architecture ») : **un seul script par côté**, qui charge les modules et les
démarre **dans l'ordre voulu**. Côté Unity : un `GameManager` qui initialise
les systèmes, au lieu de compter sur l'ordre des `Start()`.

```
src/server/
  Main.server.luau         le seul Script
  Manches.luau             sort la map de ServerStorage
  ReglagesPersonnage.luau  vitesse, saut, autorisations
src/client/
  Main.client.luau         le seul LocalScript
  Cameras/…                CameraFixe, CameraMobile
  InterfaceManche.luau     ScreenGui de la manche, boutons
  FiltreDeplacement.luau
src/shared/
  Constantes.luau
  ConfigManche.luau
```
```lua
-- src/server/Main.server.luau
local Manches = require(script.Parent.Manches)
local ReglagesPersonnage = require(script.Parent.ReglagesPersonnage)

Manches.demarrer()             -- d'abord : la map arrive dans Workspace
ReglagesPersonnage.demarrer()  -- ensuite : elle est déjà là, pas d'attente
```

**Avantages**
- **Ordre de démarrage maîtrisé** : avec plusieurs scripts, Roblox les lance
  dans un ordre qu'on ne choisit pas, d'où les `WaitForChild` « au cas où ».
- **Dépendances visibles** : chaque module dit ce dont il a besoin
  (`require`), le script principal montre tout ce qui tourne.
- Un module se relit et se teste seul.

**Règles pour que ça marche**
1. **Rien d'actif au `require`** : un module ne fait que définir ses
   fonctions ; le travail démarre dans une fonction (`demarrer()`) appelée
   par le script principal. Un `WaitForChild` sans délai ou une boucle au
   premier niveau d'un module bloquerait **tout** le démarrage.
2. **Les boucles et attentes longues dans `task.spawn`** (ou des événements
   `:Connect`), pour ne pas bloquer les modules suivants. Brancher les
   `:Connect` **en premier** : ils ne bloquent jamais.

   Cas vécu (`GestionnaireJeu.client.luau`) : `main()` appelait
   `surArriveeJoueur()` puis `RunService.PostSimulation:Connect(...)`. En
   manche 3, `surArriveeJoueur` attendait `playerGui:WaitForChild("Manche3")`
   sans délai, alors qu'aucune interface `Manche3` n'existe : attente infinie,
   le `Connect` n'était jamais atteint, le blocage des déplacements jamais
   lancé. Corrections : `Connect` en premier, `WaitForChild(nom, 5)` avec un
   cas « pas d'interface » normal, et `task.spawn` pour les étapes
   indépendantes.
3. **Une erreur au démarrage d'un module arrête les suivants** : démarrer
   les modules indépendants avec `task.spawn(Module.demarrer)`, ou les
   protéger avec `pcall`, pour qu'une panne n'éteigne pas tout le jeu.
4. **Pas de `require` en boucle** : si A charge B et B charge A, Roblox
   s'arrête sur une erreur de chargement récursif. Les dépendances vont
   dans un seul sens (par exemple : script principal → modules de manche →
   `ConfigManche` → `Constantes`).
5. **Chaque module au bon endroit** : `src/client/` s'il ne sert qu'au
   joueur (`LocalPlayer`, `PlayerGui`, caméra), `src/server/` s'il ne sert
   qu'au serveur, `src/shared/` seulement s'il sert aux deux.
6. `Main.client.luau` plutôt que `init.client.luau` : ce dernier
   transformerait le dossier `Client` lui-même en script (partie 10, « Fichier
   `init.client.luau` »).

### Passer les modules en paramètres (injection de dépendances)
Possible : le script principal fait **tous les `require`**, puis donne à
chaque module ce dont il a besoin à son démarrage. Côté Unity : l'injection
de dépendances (Zenject / VContainer), ou des références remplies par un
`GameManager` au lieu de `FindObjectOfType`.

```lua
-- src/server/ReglagesPersonnage.luau : aucun require
local ReglagesPersonnage = {}

local configManche = nil   -- fourni au démarrage

function ReglagesPersonnage.demarrer(dependances)
	configManche = dependances.ConfigManche
	-- ... branche PlayerAdded / CharacterAdded
end

return ReglagesPersonnage
```
```lua
-- src/server/Main.server.luau : tous les require ici
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConfigManche = require(ReplicatedStorage.Shared.ConfigManche)
local Manches = require(script.Parent.Manches)
local ReglagesPersonnage = require(script.Parent.ReglagesPersonnage)

Manches.demarrer({ ConfigManche = ConfigManche })
ReglagesPersonnage.demarrer({ ConfigManche = ConfigManche })
```

| Avantages | Inconvénients |
|---|---|
| Toutes les dépendances sont lisibles dans le script principal | Plus de code : chaque module reçoit une table, le script principal grossit |
| Plus de `require` croisés possibles (un module ne charge rien) | Une dépendance oubliée donne `nil`, vu seulement à l'exécution |
| On peut donner une autre version d'un module (une fausse `ConfigManche` pour tester, `CameraFixe` ou `CameraMobile` selon la manche) | Il faut faire « descendre » une dépendance de module en module si un module en démarre un autre |
| Les modules ne dépendent plus des chemins de Studio | Moins habituel dans Roblox : les exemples officiels font des `require` directs |

À savoir : ce n'est **pas nécessaire pour partager** un module. `require`
renvoie déjà **la même table** à tous les scripts d'un même côté (voir plus
haut) : deux modules qui chargent `ConfigManche` voient le même cache.
L'intérêt de l'injection est de **découpler**, pas de partager.

**Compromis conseillé** :
- `require` direct pour les modules **stables, sans état** : `Constantes`,
  petites fonctions utilitaires. Les injecter partout n'apporte rien.
- **Injection** pour ce qui **varie** ou porte un **état** : la caméra
  choisie pour la manche (`CameraFixe` / `CameraMobile`, le patron
  *Strategy*), `ConfigManche`, plus tard les `RemoteEvent`.

### Des attributs sur un script, comme des `[SerializeField]` ?
**Dans Roblox seul : oui.** Un script est un objet comme un autre : on peut
lui ajouter des attributs dans **Propriétés**, et il les lit avec
`script:GetAttribute("VitesseMarche")`. C'est très proche d'un champ
`[SerializeField]` d'un composant Unity.

**Lire l'attribut d'un script** :
- le script lui-même : `script:GetAttribute("Manche")`. `script` est une
  variable prédéfinie dans chaque script : l'objet du script qui s'exécute
  (côté Unity : `this`, ou `gameObject` pour le composant) ;
- un autre script : passer par son chemin dans l'Explorateur, par exemple
  `game:GetService("ServerScriptService").Server.Manches:GetAttribute("Manche")` ;
- suivre ses changements : `script:GetAttributeChangedSignal("Manche"):Connect(...)`.

Un script de `StarterPlayerScripts` est **copié** dans chaque joueur : la
copie garde les attributs du modèle, mais chaque joueur a la sienne (le
serveur ne peut pas la changer pour tout le monde d'un coup).

**Avec Rojo : à éviter.** Les scripts de `src/` sont **créés par Rojo à
partir des fichiers du PC**, et Rojo ne renvoie rien de Studio vers le PC
(partie 2). Un attribut ajouté dans Studio sur ces scripts n'est enregistré
dans aucun fichier, n'est pas dans Git, et risque d'être effacé quand Rojo
resynchronise le script.

Si on veut quand même un attribut sur un script synchronisé, il se déclare
**côté PC** : `$attributes` dans `default.project.json`, ou propriété
`Attributes` dans un fichier `NomDuScript.meta.json` à côté du script (à
vérifier). Mais on le modifie alors dans un fichier, plus dans l'éditeur :
autant garder une constante dans le code.

**Règle du projet :**

| Valeur | Où la mettre |
|---|---|
| Réglage de design qu'on veut ajuster **dans l'éditeur** (vitesse, champ de vision, durée…) | Attribut sur un **objet de la scène** que Rojo ne gère pas : `Configuration` dans `ServerStorage`, repère de caméra dans `Workspace` |
| Valeur technique qui change rarement | **Constante** dans le code (en MAJUSCULES, en haut du fichier) |

Côté Unity, l'équivalent le plus proche d'un `[SerializeField]` est donc
l'attribut posé sur l'**objet de la scène** : c'est lui qui joue le rôle du
GameObject qu'on règle dans l'*Inspector*.

### Comment s'exécute un script : une fois, puis il réagit
1. **Au lancement** (démarrage du serveur pour un `Script`, arrivée du joueur
   pour un `LocalScript` de `StarterPlayerScripts`), Roblox lit le script
   **une seule fois, de haut en bas**.
2. Pendant cette lecture :
   - `local function f(...) ... end` **définit** la fonction, sans
     l'exécuter (comme écrire une recette sans la cuisiner) ;
   - `evenement:Connect(f)` **inscrit** `f` auprès de l'événement, sans
     l'exécuter non plus ;
   - le reste (boucle `for`, `print`…) s'exécute immédiatement.
3. Arrivé en bas, le script a fini sa lecture **mais reste en vie** : ses
   variables existent toujours et ses fonctions restent inscrites.
4. **Ensuite, c'est Roblox qui appelle** les fonctions inscrites, chaque fois
   que l'événement se produit (un joueur arrive, un personnage apparaît, une
   image va s'afficher…), pendant toute la vie du serveur.

On parle de programmation **événementielle** : le script ne tourne pas en
boucle pour surveiller, il prépare ses réactions puis attend qu'on l'appelle.
Côté Unity : la lecture du script ≈ `Start()`, où l'on s'abonne aux
événements ; les fonctions inscrites ≈ les gestionnaires d'événements.

Exemple avec `ReglagesPersonnage.server.luau` (alors nommé `BloquerSaut`) :
```
Démarrage du serveur : lecture du script, une fois
  ├─ définit bloquerSaut           (rien ne se passe)
  ├─ définit surArriveeJoueur      (rien ne se passe)
  ├─ PlayerAdded:Connect(...)      (inscription)
  └─ boucle sur les joueurs déjà là (souvent : aucun)
Fin de la lecture. Le script attend.

Alice arrive     → Roblox appelle surArriveeJoueur(Alice)
                     └─ inscrit bloquerSaut sur CharacterAdded d'Alice
Perso d'Alice    → Roblox appelle bloquerSaut(perso)  → saut à 0
Alice fait Reset → nouveau perso → Roblox rappelle bloquerSaut(perso)
```

### Boucle `for` sur une liste, et le `_`
```lua
for index, joueur in Players:GetPlayers() do
	print(index, joueur.Name)   --> 1 Alice, puis 2 Bob…
end
```
Parcourir une liste (un tableau) donne **deux valeurs à chaque tour** : la
position (1, 2, 3… en Luau, on commence à 1) et l'élément. Quand on n'a pas
besoin de la position, on la nomme `_` :
```lua
for _, joueur in Players:GetPlayers() do
```
`_` est un nom de variable comme un autre : c'est une **convention** qui
signifie « valeur ignorée ». Elle prévient le lecteur, et l'éditeur ne signale
pas de variable inutilisée. Côté C# : ressemble à `foreach (var joueur in
joueurs)`, qui ne donne que l'élément, et au `_` des *discards*.

Dans les tutoriels, on voit souvent `for _, x in ipairs(liste) do` :
c'est l'ancienne écriture, équivalente pour un tableau.

### `RunService` : la boucle du jeu
Un jeu redessine l'écran en boucle, 60 fois par seconde ou plus. Chaque tour
est une **image** (*frame*). `RunService` donne accès à cette boucle : il
permet d'exécuter du code **à chaque image**, au bon moment.

Ordre simplifié d'une image côté client :
```
touches et souris → fonctions BindToRenderStep (par priorité) → affichage → physique → Heartbeat
```

| Outil | Où | Quand | Usage typique |
|---|---|---|---|
| `RunService:BindToRenderStep(nom, priorité, fonction)` | Client | Juste avant l'affichage, dans l'ordre des priorités | Caméra, tout ce qui doit être pile à jour à l'écran |
| `RunService:UnbindFromRenderStep(nom)` | Client | — | Arrêter la fonction (par exemple, caméra spectateur en fin de manche) |
| `RunService.Heartbeat:Connect(fonction)` | Client et serveur | Après la physique, à chaque image | Logique qui tourne en continu (chrono, déplacements scriptés) |
| `RunService:IsClient()`, `IsServer()`, `IsStudio()` | Partout | — | Savoir où tourne le code |

La fonction reçoit `dt` (*delta time*) : le temps écoulé depuis l'image
précédente, en secondes (≈ 0,016 à 60 images/s). On multiplie une vitesse
par `dt` pour que le jeu aille au même rythme sur un PC rapide et sur un
téléphone lent.

**Priorités** (`Enum.RenderPriority`) : `First` 0, `Input` 100, `Camera`
200, `Character` 300, `Last` 2000. Plus petit = plus tôt. La caméra de
Roblox tourne à 200 ; avec `Camera.Value + 1` (= 201), notre fonction passe
juste après elle et a le dernier mot sur la position de la caméra.

### Comparaison avec Unity
| Unity | Roblox | Remarque |
|---|---|---|
| `Start()` | Le code au premier niveau du script | Exécuté une fois, au lancement du script |
| `Update()` | `RunService.RenderStepped` (nouveau nom : `PreRender`) ou `BindToRenderStep` | Client seulement, avant l'affichage |
| `LateUpdate()` | `BindToRenderStep` avec une priorité après les autres | Comme dans Unity, la caméra qui suit se place **après** le reste : c'est le rôle de `Camera.Value + 1` |
| `FixedUpdate()` | `RunService.Stepped` (nouveau nom : `PreSimulation`) | Avant la physique, mais une fois **par image**, pas à pas fixe |
| — | `RunService.Heartbeat` (nouveau nom : `PostSimulation`) | Après la physique. **Le « Update » du serveur**, qui n'affiche rien |
| `Time.deltaTime` | Le paramètre `dt` reçu par la fonction | Même usage : multiplier les vitesses |
| Désactiver le composant | `connexion:Disconnect()` ou `UnbindFromRenderStep(nom)` | `:Connect()` renvoie une connexion qu'on garde pour l'arrêter |

Différence principale : dans Unity, le moteur appelle `Update()` tout seul
sur chaque composant. Dans Roblox, **rien ne tourne à chaque image tant qu'on
ne l'a pas branché** soi-même (`:Connect(...)` ou `BindToRenderStep`).

Pourquoi pas une boucle `while true do ... task.wait() end` ? Elle ne serait
pas synchronisée avec l'affichage : la caméra pourrait être placée après le
dessin de l'image et trembler.

---

## 12. Logger : `print`, `warn`, `error`

### Les trois fonctions
| Luau | Équivalent Unity | Dans Output | Effet |
|---|---|---|---|
| `print(...)` | `Debug.Log` | Texte normal | Affiche, le script continue |
| `warn(...)` | `Debug.LogWarning` | Orange | Affiche, le script continue |
| `error("message")` | `throw` / `Debug.LogError` | Rouge | **Arrête** la fonction en cours (comme une exception) |

`print` accepte plusieurs valeurs, séparées par des espaces à l'affichage :
`print("Vitesse :", vitesse)`.

### Construire un message : l'interpolation
Avec des **accents graves** (`` ` ``), on insère des valeurs entre accolades,
comme `$"..."` en C# :
```lua
print(`{personnage.Name} : vitesse {vitesse}, saut {HAUTEUR_SAUT}`)
```
Les guillemets normaux (`"..."`) n'interprètent pas les accolades. Autre
écriture : `"Vitesse : " .. vitesse` (`..` = concaténation).

Préfixer les messages par le nom du script (`[Reglages] ...`) aide à les
retrouver quand plusieurs scripts écrivent en même temps.

### Où lire les messages
- **Dans Studio** : fenêtre **Output** (*View → Output*). Chaque ligne
  indique son origine (client ou serveur) et le script. Cliquer sur une
  erreur ouvre le script à la bonne ligne. Champ de recherche pour filtrer.
- **Dans le jeu publié** : **console développeur**, touche `F9` (ou `/console`
  dans le chat). Onglets *Client* et *Server* ; l'onglet serveur n'est
  visible que par le propriétaire du jeu.

### Bonnes habitudes
- **`warn` plutôt que silence** : une valeur de secours (`or 16`) cache
  un problème. Prévenir avec `warn` quand on l'utilise.
- **Pas de `print` à chaque image** (caméra, `Heartbeat`) : 60 lignes par
  seconde noient Output et ralentissent Studio. Logger un changement
  (réapparition, nouvelle valeur), pas un état permanent.
- Retirer ou réduire les logs de mise au point une fois le problème réglé.
- Pour suivre pas à pas : **points d'arrêt** (*breakpoints*) dans l'éditeur de
  scripts de Studio, comme dans le débogueur de Unity (clic dans la marge,
  puis `F5`).

### Messages courants dans Sortie (Output)
**`Infinite yield possible on 'X:WaitForChild("Nom")'`** (orange)
`WaitForChild` attend depuis plus de 5 secondes un enfant `Nom` dans `X`, et
il n'arrive pas. Le script est **bloqué à cette ligne** : rien de ce qui suit
ne s'exécute. Causes habituelles :
- l'objet a été créé **pendant un test** : tout ce qui est fait pendant un
  test disparaît à l'arrêt ;
- le **nom** ne correspond pas exactement (majuscules, espace en trop, accent,
  `Configuration` laissé par défaut) ;
- l'objet est **ailleurs** (autre service, ou rangé dans un sous-dossier) ;
- la place n'a pas été enregistrée et Studio a été rouvert.

Conséquence fréquente : un `WaitForChild` **au premier niveau** du script
qui ne se termine jamais bloque **toutes les lignes suivantes**. Si le
`BindToRenderStep` ou le `:Connect(...)` est en bas du fichier, la fonction
n'est **jamais appelée**, sans autre erreur que ce message orange. Mettre un
délai à chaque `WaitForChild` (`WaitForChild(nom, 5)`) et un `warn` si le
résultat vaut `nil`.

Pour voir ce que contient réellement le conteneur au lancement :
```lua
for _, enfant in ServerStorage:GetChildren() do
	print(enfant.Name, enfant.ClassName)
end
```

Vérifier le nom **après chaque modification** : un objet créé avec `+`
garde le nom de sa classe (`Configuration`, `Part`, `Script`…) tant qu'on ne
le renomme pas (`F2`).

Pour ne pas bloquer le script indéfiniment : `WaitForChild("Nom", 5)`
abandonne après 5 secondes et renvoie `nil`. Prévoir alors un `warn` et des
valeurs par défaut.

**`attempt to index nil with 'FindFirstChild'`** sur un service
(`ServerStorage`, `ReplicatedStorage`…) : la variable n'a pas été déclarée.
Seuls `game`, `workspace` et `script` existent d'office ; chaque service se
récupère en haut du script :
`local ServerStorage = game:GetService("ServerStorage")`.
Et côté **client**, `ServerStorage` existe mais est **vide** : son contenu
n'est jamais envoyé aux joueurs. Tout ce qui y touche (sortir une map,
lire des réglages) se fait dans un script **serveur**.

**`Attempted to call require with invalid argument(s)`** : `require` a
reçu autre chose qu'un `ModuleScript`, le plus souvent **`nil`**. Cas
typique : `require(PlayerScripts:FindFirstChild("PlayerModule"))` au
démarrage d'un script client : le module n'est pas encore là,
`FindFirstChild` (qui n'attend pas) renvoie `nil`. Utiliser
`WaitForChild("PlayerModule")`.

**`ContentId: rbxassetid://... failed due to: Asset type does not match
requested type`** (source *Studio*)
Une ressource (image, son, accessoire d'avatar…) chargée avec un mauvais type,
souvent par Studio lui-même ou un élément de l'avatar. Si l'identifiant
n'apparaît nulle part dans nos scripts ni dans la scène, l'ignorer.

Cas vécu (2027-01-01) : « je ne charge plus ma manche 4 » avec ce message
(`rbxassetid://203785492`, absent de la scène). Le message n'y était pour
rien : `GestionnaireJeu.client.luau` contenait une faute de frappe (`endd`
au lieu de `end`). **Une erreur de syntaxe empêche tout le script de
démarrer** : ni caméra, ni interface, ni dash. Dans la Sortie, chercher le
message **rouge** qui porte le nom du script et un numéro de ligne, et lancer
`python3 outils/verifier.py` : il la trouve avant Studio.

**`Hello world!`** venant d'un script nommé `Script` : script créé dans Studio
avec `+`, qui contient ce `print` par défaut. Le retrouver dans l'Explorateur
(recherche en haut de la fenêtre) et le supprimer s'il ne sert à rien.

---

## 13. Interface (UI) : les boutons d'action de la manche 2

Besoin (`3C.md`, 2.2) : une barre de 6 boutons en bas de l'écran ; un clic (ou
un toucher, une touche `1` à `6`, un bouton de manette) choisit l'action ; le
premier choix est définitif (M2-K6) ; le **serveur** vérifie la réponse.

### Les objets d'interface

| Objet Roblox | Rôle | Côté Unity |
|---|---|---|
| `ScreenGui` | Un « écran » d'interface posé sur la vue du joueur | `Canvas` (Screen Space - Overlay) |
| `Frame` | Un rectangle qui regroupe d'autres éléments | `Panel` (Image + RectTransform) |
| `TextButton` / `ImageButton` | Bouton avec texte / avec image (icône) | `Button` |
| `TextLabel` / `ImageLabel` | Texte / image non cliquables | `Text` / `Image` |
| `UIListLayout` | Aligne les enfants en ligne ou en colonne | `Horizontal / Vertical Layout Group` |
| `UIGridLayout` | Range les enfants en grille | `Grid Layout Group` |
| `UIAspectRatioConstraint` | Garde les proportions (bouton carré sur tous les écrans) | `Aspect Ratio Fitter` |
| `UICorner`, `UIStroke` | Coins arrondis, contour | Sprite arrondi, `Outline` |

### Où la construire : dans Studio, dans `StarterGui`
L'interface se **construit à la souris dans Studio**, comme la map : c'est de
la scène, pas du code. On la range dans **`StarterGui`** : à chaque
apparition, Roblox copie son contenu dans **`Players > <joueur> > PlayerGui`**,
et c'est cette copie que le joueur voit (même principe que
`StarterPlayerScripts`, partie 9).

**`PlayerGui` est créé par Roblox**, on ne le crée jamais soi-même. À
l'arrivée d'un joueur, Roblox ajoute dans `Players` un objet `Player` à son
nom, avec quatre dossiers :

| Dossier | Rempli avec | Rôle |
|---|---|---|
| `PlayerGui` | La copie de `StarterGui` | L'interface que **ce** joueur voit |
| `PlayerScripts` | La copie de `StarterPlayerScripts` | Ses scripts client |
| `Backpack` | La copie de `StarterPack` | Ses outils (inventaire) |
| `StarterGear` | Vide | Outils redonnés à chaque apparition |

En mode édition, `Players` est vide : on ne voit `PlayerGui` qu'**en test**
(Play), dans `Players > <ton nom> > PlayerGui`. Côté Unity : `StarterGui` est
le prefab, `PlayerGui` l'instance de chaque joueur. Dans un `LocalScript`,
on y accède par `Players.LocalPlayer:WaitForChild("PlayerGui")` ; le
`WaitForChild` est une précaution, il est presque toujours déjà là.

`StarterGui` n'est pas dans `default.project.json` : **Rojo n'y touche pas**,
rien n'y sera effacé. Elle est sauvegardée avec la place (cloud + instantanés
dans `places/`).

Pour la manche 2, une arborescence possible :
```
StarterGui
└── BoutonsActions        (ScreenGui)  ResetOnSpawn = false
    └── Barre             (Frame)      en bas de l'écran
        ├── UIListLayout               FillDirection = Horizontal, centré
        ├── Asseoir       (TextButton) attribut Action = "Asseoir"
        ├── Danser        (TextButton) attribut Action = "Danser"
        └── ...                        (6 boutons)
```
- Créer : survoler `StarterGui` dans l'Explorateur → **`+`** → `ScreenGui`,
  puis `+` sur le `ScreenGui` → `Frame`, etc.
- Tant que la `ScreenGui` est sélectionnable dans l'Explorateur, elle
  s'affiche dans la vue de Studio : on la règle en direct.
- **`ResetOnSpawn = false`** : sinon l'interface est recréée (et les scripts
  perdent leurs boutons) à chaque réapparition du personnage.
- Un **attribut `Action`** (texte) sur chaque bouton : le script lit le nom de
  l'action sans dépendre du texte affiché, qu'on pourra changer librement.

⚠️ **Le `UIListLayout` n'est pas un conteneur.** C'est un réglage posé **à
côté** des boutons, au même niveau, dans la `Frame` : il range ses **frères**.
Un bouton glissé **dans** le `UIListLayout` disparaît de l'écran, car Roblox
n'affiche que les éléments dont le parent est un élément d'interface
(`Frame`, `ScreenGui`…). Même chose pour `UICorner`, `UIStroke`,
`UIAspectRatioConstraint` : ils modifient leur **parent** et ne contiennent
rien. Côté Unity : un `Layout Group` est un composant du `Panel`, pas un
objet enfant.
```
Barre (Frame)              ✅           Barre (Frame)              ❌
├── UIListLayout                        └── UIListLayout
├── Asseoir (TextButton)                    └── Asseoir (invisible)
└── Danser (TextButton)
```
Autres causes d'un bouton invisible : la `Frame` parente a une taille nulle
(`Size` à `{0, 0}, {0, 0}`, et le bouton en *Scale* fait alors 0 aussi), ou la
`ScreenGui` a `Enabled` décoché. L'ordre des boutons dans la barre se règle
avec leur propriété `LayoutOrder` (1, 2, 3…), pas avec l'ordre de
l'Explorateur (qui est alphabétique).

### Tailles et positions : `UDim2` (Scale + Offset)
Chaque élément a une **`Size`** et une **`Position`** de type `UDim2`, en deux
parties par axe : `{Scale, Offset}`.
- **Scale** : une fraction du parent (`0.5` = la moitié). **À privilégier** :
  s'adapte à toutes les tailles d'écran.
- **Offset** : des pixels fixes. Un bouton de 100 pixels est énorme sur
  téléphone et minuscule sur grand écran.

Réglages de départ pour la barre :

| Élément | Propriété | Valeur | Effet |
|---|---|---|---|
| `Barre` | `AnchorPoint` | `0.5, 1` | Le point d'accroche est le milieu du bord bas |
| `Barre` | `Position` | `{0.5, 0}, {1, -10}` | Centrée, collée en bas (10 pixels de marge) |
| `Barre` | `Size` | `{0.9, 0}, {0.18, 0}` | 90 % de la largeur, 18 % de la hauteur |
| `Barre` | `BackgroundTransparency` | `1` | Barre invisible, seuls les boutons se voient |
| Chaque bouton | `Size` | `{0.15, 0}, {1, 0}` | 6 boutons de 15 % côte à côte |
| Chaque bouton | + `UIAspectRatioConstraint` | `AspectRatio = 1` | Reste carré |

### Ancrer un élément, comme dans Unity
Pas de sélecteur d'ancres (*Anchor Presets*) dans Roblox : l'ancrage se
fait avec **deux propriétés** combinées.

| Unity (`RectTransform`) | Roblox | Rôle |
|---|---|---|
| *Pivot* | `AnchorPoint` | Le point **de l'élément** qui sert de repère : `0, 0` = coin haut-gauche, `0.5, 1` = milieu du bord bas |
| *Anchors* (position de l'ancre dans le parent) | Partie **Scale** de `Position` | **Où** ce point se place dans le parent : `{0.5, 0}, {1, 0}` = milieu du bas |
| *Pos X / Pos Y* (décalage depuis l'ancre) | Partie **Offset** de `Position` | Marge en pixels : `{1, -10}` = 10 pixels au-dessus du bas |
| *Stretch* (ancres min / max écartées) | Partie **Scale** de `Size` | `{1, 0}` = toute la largeur du parent |
| *Left / Right* en mode stretch | Offset **négatif** de `Size` | `{1, -20}` = toute la largeur moins 20 pixels |

Les « presets » les plus courants :

| Ancré… | `AnchorPoint` | `Position` |
|---|---|---|
| En haut à gauche | `0, 0` | `{0, 0}, {0, 0}` |
| En haut au centre | `0.5, 0` | `{0.5, 0}, {0, 0}` |
| Au centre | `0.5, 0.5` | `{0.5, 0}, {0.5, 0}` |
| En bas au centre | `0.5, 1` | `{0.5, 0}, {1, 0}` |
| En bas à droite | `1, 1` | `{1, 0}, {1, 0}` |

Règle : **mettre les mêmes valeurs** dans `AnchorPoint` et dans la partie
Scale de `Position`. L'élément reste alors collé à ce bord, quelle que soit
la taille de l'écran.

⚠️ **Ne pas placer l'élément à la souris.** Le glisser dans la vue de Studio
réécrit sa `Position` avec des valeurs quelconques (par exemple
`{0.197, 0}, {0.847, 0}`) et laisse `AnchorPoint` à `0, 0` : l'élément semble
bien placé sur cet écran, mais se décale sur un écran d'une autre largeur.
Symptôme typique : les boutons sont centrés **dans** la barre (grâce au
`UIListLayout`), mais la barre n'est pas centrée à l'écran. Taper les valeurs
dans les Propriétés.

Compléments utiles :
- **`UISizeConstraint`** (dans l'élément) : taille minimale / maximale en
  pixels, pour que la barre ne devienne ni minuscule sur téléphone ni géante
  sur un grand écran.
  Valeurs de départ pour la barre de la manche 2 (`Size` = `{0.9, 0}, {0.18, 0}`,
  boutons carrés à 15 % de la largeur) :

  | Propriété | Valeur | Pourquoi |
  |---|---|---|
  | `MinSize` | `360, 60` | Boutons d'au moins ≈ 55 pixels : assez grands pour le pouce (les guides mobiles visent 44 à 48 au minimum) |
  | `MaxSize` | `720, 120` | Sur un écran de PC en 1920 × 1080, la barre ferait sinon 1728 × 194 pixels : boutons d'environ 108 pixels au lieu de 190 |

  Ce sont des pixels « logiques » : un téléphone en paysage fait environ
  800 × 380, quelle que soit la finesse de son écran. Avec ces valeurs, la
  taille n'est contrainte que sur les grands écrans ; sur téléphone, la
  barre garde ses 90 % × 18 %. À ajuster à l'émulateur d'appareil, en
  vérifiant que la barre ne passe pas sous le joystick et le bouton de saut
  tactiles de Roblox (coins bas gauche et bas droit).
- **`UIPadding`** (dans la `Frame`) : marges intérieures, comme le *Padding*
  d'un `Layout Group`.
- **`ScreenGui.ScreenInsets`** : `DeviceSafeInsets` garde l'interface hors
  des encoches et des bords arrondis des téléphones (la *Safe Area* d'Unity).

**Vérifier sur téléphone** : onglet **Test** → **émulateur d'appareil
(Device)**, choisir un téléphone. C'est là qu'on voit si les boutons restent
assez grands pour le pouce (sinon : `UIGridLayout`, deux rangées de 3).

### Réagir au clic : `Activated`
L'interface est **côté client** : c'est un `LocalScript` (`src/client/`) qui
écoute les boutons, dans la copie du joueur (`PlayerGui`).

**« Attacher » du code à un bouton** : Roblox n'a pas d'équivalent du champ
`On Click ()` de l'Inspector d'Unity, où l'on glisse une méthode. On
**branche une fonction en code** sur l'événement du bouton
(`bouton.Activated:Connect(fonction)`), comme un
`button.onClick.AddListener(fonction)`. Le script ne se met pas **dans** le
bouton (ce serait un script créé dans Studio, que Rojo ne gère pas) : il est
dans `src/client/` et va chercher le bouton par son chemin dans `PlayerGui`,
avec `WaitForChild` (l'interface arrive à l'apparition du personnage).

```lua
local Players = game:GetService("Players")

local joueur = Players.LocalPlayer
local ecran = joueur:WaitForChild("PlayerGui"):WaitForChild("BoutonsActions", 5)
local barre = ecran:WaitForChild("Barre")

local function choisirAction(action)
	print("Action choisie :", action)
end

for _, bouton in barre:GetChildren() do
	if bouton:IsA("GuiButton") then          -- TextButton et ImageButton, pas le UIListLayout
		bouton.Activated:Connect(function()
			choisirAction(bouton:GetAttribute("Action"))
		end)
	end
end
```
- **`Activated`** plutôt que `MouseButton1Click` : il se déclenche à la souris,
  au toucher **et** à la manette (bouton sélectionné + `A`). Un seul
  événement pour toutes les plateformes. Côté Unity : `Button.onClick`.
- **N'afficher l'interface qu'en manche 2** : voir plus bas, « Une
  interface pour une seule manche ».
- **Griser / verrouiller** (M2-K6, M2-K7) : `bouton.Interactable = false`
  désactive le bouton (plus de clic) ; changer en plus `BackgroundColor3` ou
  `BackgroundTransparency` pour que ça se voie.

### Une interface pour une seule manche
Chaque manche a **sa ou ses `ScreenGui`**, toutes rangées dans `StarterGui`,
chacune avec un **attribut `Manche`** (texte, par exemple `Manche2`). Un
script client coche **`Enabled`** sur celles de la manche en cours et le
décoche sur les autres. Côté Unity : un `Canvas` par manche, activé ou
désactivé.

```
StarterGui
├── ActionsManche2     (ScreenGui)  attribut Manche = "Manche2"
├── ChronoManche2      (ScreenGui)  attribut Manche = "Manche2"
├── DashManche4        (ScreenGui)  attribut Manche = "Manche4"
└── ...                (sans attribut = interface commune, jamais touchée)
```

```lua
local Players = game:GetService("Players")

local function reglerEcran(ecran, nomManche)
	if not ecran:IsA("ScreenGui") then
		return
	end
	local mancheEcran = ecran:GetAttribute("Manche")
	if mancheEcran ~= nil then          -- sans attribut : interface commune, on n'y touche pas
		ecran.Enabled = (mancheEcran == nomManche)
	end
end

local function chargerInterface()
	local manche = ConfigManche.getManche()
	if manche == nil then
		return
	end
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	-- Les copies de StarterGui peuvent arriver APRÈS le démarrage du script
	playerGui.ChildAdded:Connect(function(ecran)
		reglerEcran(ecran, manche.Name)
	end)
	for _, ecran in playerGui:GetChildren() do
		reglerEcran(ecran, manche.Name)
	end
end
```
- **`ChildAdded` + boucle** : même raisonnement que `PlayerAdded` + boucle
  sur les joueurs (partie 7). Roblox copie `StarterGui` dans `PlayerGui` à
  l'apparition du personnage, ce qui peut se produire après le démarrage des
  scripts de `StarterPlayerScripts`.
- **`ResetOnSpawn = false`** sur chaque `ScreenGui` : sinon elle est recopiée
  à chaque réapparition et l'état des boutons (grisés, choix fait) est perdu.
- **Dans Studio** : décocher `Enabled` sur les interfaces des autres manches
  pour n'en voir qu'une à la fois dans la vue. Le script les règle de toute
  façon au lancement.
- **Variante retenue : la `ScreenGui` porte le nom de la manche** (`Manche2`)
  au lieu d'un attribut. Toutes les interfaces de manche ont `Enabled`
  **décoché** dans `StarterGui`, et le script n'allume que la bonne :
  ```lua
  local ecran = playerGui:WaitForChild(manche.Name, 10)
  if ecran then
  	ecran.Enabled = true
  end
  ```
  Pièges : deux `ScreenGui` ne peuvent pas porter le même nom
  (`WaitForChild` ne renvoie que la première), donc **une seule `ScreenGui`
  par manche**, avec plusieurs `Frame` dedans si besoin. Et ne **jamais**
  décocher toutes les autres `ScreenGui` du `PlayerGui` : Roblox y range
  aussi les siennes, dont **`TouchGui`** (joystick et bouton de saut sur
  téléphone).

  Pour pouvoir laisser `Enabled` coché dans Studio, parcourir le `PlayerGui`
  (`GetChildren` + `ChildAdded`, comme plus haut) en ne touchant **que les
  `ScreenGui` dont le nom commence par `Manche`** :
  ```lua
  local function reglerEcran(ecran, nomManche)
  	if ecran:IsA("ScreenGui") and ecran.Name:sub(1, 6) == "Manche" then
  		ecran.Enabled = (ecran.Name == nomManche)
  	end
  end
  ```
  `ecran.Name:sub(1, 6)` : les 6 premiers caractères du nom (`string.sub`).
  `TouchGui` et les autres interfaces de Roblox ne sont pas touchées.
- **Variante** : une seule `ScreenGui` et une `Frame` par manche. Même
  principe avec `Visible` au lieu de `Enabled` (une `Frame` cachée cache tout
  son contenu).
- **Les touches `1` à `6`** ne dépendent pas de `Enabled` : ne les relier
  (`BindAction`) qu'en manche 2, et les détacher (`UnbindAction`) à la fin.
- **Manche qui change en cours de partie** (plus tard) : relancer le réglage
  sur `GetAttributeChangedSignal("Manche")` de la `Configuration`.

### Ranger les interfaces dans `ServerStorage` et les mettre dans `StarterGui` au bon moment ?
Possible, mais **piégeux** : `StarterGui` n'est copié dans `PlayerGui` **qu'à
l'apparition du personnage**. Une `ScreenGui` placée dans `StarterGui` après
coup n'arrive pas chez les joueurs déjà apparus, seulement à leur prochaine
réapparition. Aujourd'hui ça marcherait (la manche est choisie au lancement
du serveur, avant l'arrivée des joueurs), mais plus le jour où les manches
s'enchaîneront dans une même partie : les joueurs seront déjà là et ne
réapparaîtront pas forcément.

Si l'on veut vraiment sortir les interfaces de `StarterGui`, la bonne façon
est de **copier la `ScreenGui` directement dans le `PlayerGui`** :
- **Par le serveur** : `ecran:Clone().Parent = joueur.PlayerGui` pour chaque
  joueur (`PlayerAdded` + boucle). Ce que le serveur met dans un `PlayerGui`
  est envoyé à ce joueur seulement.
- **Par le client**, plus simple : ranger les interfaces dans
  `ReplicatedStorage` (hors de `Shared`, ou dans la map de la manche) et
  faire `ecran:Clone().Parent = playerGui` dans un `LocalScript`.

Dans les deux cas : `ResetOnSpawn = false` obligatoire (sinon la copie est
supprimée à la réapparition), et l'interface n'est **plus visible dans la vue
de Studio** pour la régler : il faut la glisser temporairement dans
`StarterGui` pour travailler dessus. C'est pourquoi on garde, pour l'instant,
les interfaces dans `StarterGui` avec l'attribut `Manche`.

### Touches `1` à `6` et manette : `ContextActionService`
`ContextActionService:BindAction` relie **plusieurs entrées à une même
fonction**, ce qui colle aux décisions M2-K4 et M2-K5 :
```lua
local ContextActionService = game:GetService("ContextActionService")

local function surTouche(nomAction, etat, _entree)
	if etat == Enum.UserInputState.Begin then   -- à l'appui, pas au relâchement
		choisirAction(nomAction)
	end
	return Enum.ContextActionResult.Sink         -- la touche ne sert à rien d'autre
end

ContextActionService:BindAction("Asseoir", surTouche, false, Enum.KeyCode.One, Enum.KeyCode.ButtonA)
-- ... une ligne par action ; UnbindAction("Asseoir") à la fin de la manche
```
Les touches du haut s'appellent `One`, `Two`… `Six` (pas les chiffres du pavé
numérique, `KeypadOne`…). Sur AZERTY, Roblox lit la position : pas besoin de
`Maj`. `ButtonA`, `ButtonB`, `ButtonX`, `ButtonY`, `ButtonL1`, `ButtonR1` pour
la manette. Le 3ᵉ argument (`false`) : ne pas créer de bouton tactile
automatique, on a déjà les nôtres.

### Prévenir le serveur : un `RemoteEvent`
Le clic a lieu chez le joueur ; c'est le **serveur** qui compte les points
(`3C.md`, 2.2.5). Un **`RemoteEvent`** transporte le message client → serveur.
Côté Unity : un `ServerRpc` (Netcode) / une `Command` (Mirror).

1. Créer un `RemoteEvent` nommé `ChoixAction` dans **`ReplicatedStorage`**
   (les deux côtés doivent le voir), **hors de `Shared`** (Rojo efface ce
   qu'on y crée dans Studio, partie 2).
2. Client : `ChoixAction:FireServer(action)`.
3. Serveur :
   ```lua
   ChoixAction.OnServerEvent:Connect(function(joueur, action)
   	-- joueur : ajouté par Roblox, impossible à falsifier
   	-- action : envoyée par le client, donc À VÉRIFIER
   end)
   ```
Le premier paramètre côté serveur est **toujours le joueur qui envoie**,
ajouté automatiquement. Tout le reste vient du client et peut être truqué
(partie 9, règle de sécurité) : le serveur vérifie que l'action existe, que le
temps de réponse est ouvert et que le joueur n'a pas déjà répondu (M2-K6). Le
verrouillage des boutons côté client n'est que du confort : la vraie règle
est sur le serveur.

### Jouer une animation depuis un bouton
Correspondance avec Unity :

| Roblox | Unity | Rôle |
|---|---|---|
| `Animation` (objet avec un `AnimationId`) | `AnimationClip` | La ressource : les poses clés |
| `Animator` (dans le `Humanoid`) | `Animator` | Ce qui joue les animations sur le squelette |
| `AnimationTrack` (renvoyé par `LoadAnimation`) | Un état prêt à jouer | `:Play()`, `:Stop()`, vitesse, fondu |
| `Priority` de la piste | Poids des *layers* | Quelle animation l'emporte quand plusieurs jouent |

Pas d'*Animator Controller* : on charge des pistes et on les joue à la
demande ; leur **priorité** décide qui l'emporte.

**1. Créer l'animation** : onglet **Avatar** → **Éditeur d'animation
(Animation Editor)**, sur un mannequin (*Rig Builder*, même onglet), du **même
type que les avatars du jeu** (R15 par défaut). On pose les images clés, puis
on **publie** l'animation sur Roblox (menu `…` de l'éditeur) : on obtient un
`AnimationId` (`rbxassetid://...`). Deux réglages dans l'éditeur :
- **Priorité `Action`** : sinon le script `Animate` du personnage (marche,
  inactivité) écrase l'animation et elle ne se voit pas.
- **Boucle (*Looping*)** pour les poses qui doivent durer (s'asseoir, danser)
  jusqu'au `:Stop()`.

Une animation ne peut être jouée que dans un jeu qui **appartient au même
propriétaire** (le compte, ou le groupe si le jeu est dans un groupe), sauf
celles de Roblox. Pour tester le code avant d'avoir ses animations : pendant
un test, `Workspace > <ton nom> > Animate` contient les animations par défaut
de Roblox (`dance`, `cheer`, `wave`…), utilisables partout.

**1 bis. Reprendre des animations existantes** (sans les créer) :

| Source | Utilisable dans notre jeu ? | Comment récupérer l'`AnimationId` |
|---|---|---|
| Animations par défaut du personnage (script `Animate`) | Oui, elles appartiennent à Roblox | Pendant un test : `Workspace > <ton nom> > Animate > dance > Animation1` (ou `sit`, `cheer`, `wave`, `point`, `laugh`…), propriété `AnimationId` à copier |
| Emotes et animations de la boutique d'avatars (catégorie *Emotes*) | En principe oui, elles appartiennent à Roblox (R15) | L'identifiant affiché dans l'adresse de la page est celui de l'**article**, pas forcément celui de l'animation : à vérifier en test |
| Animations publiées par d'autres créateurs (Boutique des créateurs / Toolbox) | **Seulement si** l'animation est en **Utilisation libre (Open Use)** ou si son créateur a donné la permission à notre jeu (confidentialité des ressources, *asset privacy*) ; sinon elle ne se charge pas | Page de l'animation dans le Creator Hub : vérifier qu'elle est *Open Use* |
| Modèle de la Toolbox qui contient la **source** de l'animation (`KeyframeSequence`) | Oui, après l'avoir **republiée à son nom** : ouvrir la source dans l'Éditeur d'animation, puis *Publish to Roblox* | Respecter la licence indiquée par le créateur |

Règle générale (docs Roblox, *Asset privacy*) : une ressource **Restricted**
ne se charge, dans Studio comme en jeu, que pour les créateurs et les jeux
auxquels son propriétaire a donné la permission ; une ressource **Open Use**
est utilisable par tous. Sources :
[Asset privacy](https://create.roblox.com/docs/projects/assets/privacy),
[Creator Store](https://create.roblox.com/docs/production/creator-store),
[Sharing Animation Assets with Connections and Groups](https://devforum.roblox.com/t/sharing-animation-assets-with-connections-and-groups/3892540).

Une animation refusée ne plante pas le script : la Sortie affiche un message
du type `Failed to load animation` et le personnage ne bouge pas. Tester
chaque identifiant une fois, dans un test.

Pour la manche 2 : `sit` pour « s'asseoir » et `dance` pour « danser »
existent par défaut ; applaudir, sauter à cloche-pied, jumping jacks et le
6/7 sont à chercher dans les emotes de la boutique, ou à créer.

**2. Ranger les animations** : un dossier `AnimationsManche2` dans
`ReplicatedStorage` (hors de `Shared`), avec un objet `Animation` par
action, **nommé comme l'attribut `Action` du bouton** (`Asseoir`,
`Danser`…), et son `AnimationId` dans les Propriétés. `ReplicatedStorage`,
car le serveur en aura besoin aussi : la RH jouera les mêmes animations.

**3. Charger puis jouer** (script client) :
```lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local joueur = Players.LocalPlayer
local animations = ReplicatedStorage:WaitForChild("AnimationsManche2")

local pistes = {}         -- nom de l'action -> AnimationTrack
local pisteEnCours = nil

local function chargerAnimations(personnage)
	local humanoid = personnage:WaitForChild("Humanoid")
	local animator = humanoid:WaitForChild("Animator")
	table.clear(pistes)
	pisteEnCours = nil
	for _, animation in animations:GetChildren() do
		if animation:IsA("Animation") then
			pistes[animation.Name] = animator:LoadAnimation(animation)
		end
	end
end

local function jouerAction(action)
	local piste = pistes[action]
	if piste == nil then
		warn(`[Animations] Pas d'animation pour l'action {action}`)
		return
	end
	if pisteEnCours then
		pisteEnCours:Stop()
	end
	piste:Play()
	pisteEnCours = piste
end

joueur.CharacterAdded:Connect(chargerAnimations)
if joueur.Character then
	chargerAnimations(joueur.Character)
end
```
Puis, dans la boucle des boutons : `jouerAction(bouton:GetAttribute("Action"))`.
- **`LoadAnimation` une fois par personnage**, `:Play()` à chaque clic. À
  chaque apparition, le `Humanoid` est neuf : les anciennes pistes ne servent
  plus, d'où le `CharacterAdded`.
- `Animator:LoadAnimation` attend un **objet `Animation`**, pas un texte
  `rbxassetid://...`. Pour partir d'un identifiant :
  `Instance.new("Animation")`, puis lui donner son `AnimationId`.
- `Humanoid:LoadAnimation` existe encore mais est **obsolète** : passer par
  l'`Animator`.
- **Retour à l'inactivité** : `pisteEnCours:Stop()` à la fin du temps de
  réponse ; le script `Animate` reprend l'animation d'attente tout seul.

**Les autres joueurs la voient-ils ?** Oui : une animation jouée par le
client sur **son propre personnage** (via l'`Animator` du `Humanoid`) est
répliquée automatiquement aux autres. Pas besoin de `RemoteEvent` pour le
visuel. En revanche, le **choix** du joueur (qui compte pour les points,
M2-K6) passe quand même par le `RemoteEvent`, et c'est le serveur qui
décide.

### Un « événement » pour demander une animation ?
Roblox ne fournit pas d'événement « fais danser ce personnage » : on
**crée** ses propres événements, avec deux objets selon qui parle à qui.

| Objet | Entre qui | Envoyer | Recevoir | Côté Unity |
|---|---|---|---|---|
| `BindableEvent` | Deux scripts **du même côté** (client ↔ client, serveur ↔ serveur) | `evenement:Fire("Danser")` | `evenement.Event:Connect(fonction)` | Un `event` C# / `UnityEvent` |
| `RemoteEvent` | Le **client et le serveur** | Client : `:FireServer("Danser")` ; serveur : `:FireClient(joueur, ...)` ou `:FireAllClients(...)` | Serveur : `.OnServerEvent` (reçoit d'abord le joueur) ; client : `.OnClientEvent` | Un RPC (Netcode) |

On les crée dans Studio, dans `ReplicatedStorage` (hors de `Shared`), ou
par code avec `Instance.new("BindableEvent")`.

Pour la manche 2 :
- **Le bouton et l'animation dans deux scripts client** : le script des
  boutons fait `ActionChoisie:Fire(action)` (`BindableEvent`), le script des
  animations écoute `ActionChoisie.Event` et appelle `jouerAction`. Aucun
  des deux ne connaît l'autre. Dans un seul script, un simple appel de
  fonction suffit.
- **Le joueur répond** : le client joue l'animation tout de suite (réactif)
  **et** envoie `ChoixAction:FireServer(action)` (`RemoteEvent`) pour que le
  serveur compte le point.
- **La RH montre l'action** : c'est un personnage non joueur, contrôlé par
  le serveur. Le serveur charge et joue l'animation **directement** sur son
  `Animator` ; elle est répliquée à tous les joueurs, sans événement.
- **Faire danser le personnage d'un joueur depuis le serveur** est aussi
  possible (`LoadAnimation` + `:Play()` sur l'`Animator` de son personnage,
  dans un script serveur) : utile si c'est le serveur qui décide.

**`humanoid:PlayEmote("dance")` ne marche pas pour nos actions** (erreur
réelle, consignée ici) : `PlayEmote` cherche l'emote **par son nom dans la
`HumanoidDescription`** du personnage, c'est-à-dire les emotes équipées sur
l'avatar du joueur dans sa boutique, et **lève une erreur** si le nom n'y est
pas. `dance`, `wave`, `cheer` ne sont pas dans cette liste : ce sont des
animations du script `Animate`, déclenchées par la commande de chat
`/e dance`, pas par `PlayEmote`. De plus, `PlayEmote` est **obsolète**,
remplacée par `PlayEmoteAsync` (même principe). Pour jouer une animation
choisie par le jeu : `LoadAnimation` + `:Play()`, avec l'`AnimationId` de la
danse par défaut (R15 : `rbxassetid://507771019`, lu dans
`Animate > dance > Animation1`).

Avec `LoadAnimation` sur une animation par défaut, régler **la priorité** :
les animations de Roblox ont une priorité basse et se mélangent avec
l'animation d'attente du script `Animate`, qui tourne en même temps.
```lua
local piste = animator:LoadAnimation(animation)
piste.Priority = Enum.AnimationPriority.Action   -- passe devant marche et attente
piste:Play()
```

### Ordre de travail conseillé
1. Construire `BoutonsActions` dans Studio, vérifier à l'émulateur d'appareil.
2. `LocalScript` : `Activated` → `print` de l'action.
3. Touches `1` à `6` et manette.
4. `RemoteEvent` + script serveur qui reçoit (`print` côté serveur d'abord).
5. Les animations : d'abord avec celles de Roblox (`Animate`), puis les
   nôtres (Éditeur d'animation → dossier `AnimationsManche2` →
   `LoadAnimation` → `:Play()`).
6. Ensuite seulement : grisage, chronomètre, points.

---

## 14. Modèles 3D : de l'IA jusqu'au jeu

Pour les objets de décor (bureaux, chaises, machine à café…). Les
personnages des joueurs restent les avatars Roblox : pas besoin de les modéliser.

### La chaîne complète
1. **Image, puis modèle 3D** avec ComfyUI (SDXL puis Hunyuan3D) : tout est
   dans `COMFYUI_FAQ.md`, partie 6. Résultat : un `.glb`.
2. **Nettoyage dans Blender** : réduire le nombre de triangles, mettre à
   l'échelle, exporter en `.fbx` ou `.obj`.
3. **Import dans Studio** : voir ci-dessous.

### Les limites de Roblox à respecter
| Limite | Valeur |
|---|---|
| Triangles par maillage (`MeshPart`) | **20 000** maximum |
| Taille d'une texture | 1024 × 1024 maximum |
| Formats acceptés | `.fbx`, `.obj` (et glTF / `.glb` dans les versions récentes) |

Un modèle sorti d'une IA en compte souvent des centaines de milliers : dans
Blender, modificateur **Decimate** (Décimer) jusqu'à 5 000–15 000 triangles
pour un objet de décor. Équivalent Unity : le budget de polygones d'un *prop*.

**Échelle** : 1 *stud* ≈ 28 cm, un avatar fait environ 5 studs de haut.
L'importateur propose de mettre à l'échelle ; vérifier à côté d'un personnage.

### Importer dans Studio
- **Fichier → Importer en 3D** (*File → Import 3D*), à confirmer dans Studio en
  français. Une fenêtre d'aperçu permet de régler l'échelle et l'orientation
  avant de valider.
- Studio sous Flatpak ne voit que `~/last-candidate` : exporter le fichier
  depuis Blender **dans ce dossier**.
- Le résultat est un **`MeshPart`** : un `Part` dont la forme vient du fichier.
  Le maillage et la texture sont envoyés sur Roblox et passent la **modération**.
- **Collisions** : propriété `CollisionFidelity`. Mettre `Box` ou `Hull` pour
  un décor (plus léger que `Default`), `PreciseConvexDecomposition` seulement si
  les joueurs doivent épouser la forme. Penser à `Anchored = true`.

### Sans texture, c'est souvent mieux
Une texture générée par IA passe mal sur un petit objet. Un maillage sans
texture + une **couleur** (`Color`) et un **matériau** Roblox (`Material` :
`SmoothPlastic`, `Wood`…) donne un style net, cohérent avec le ton satirique
et léger du jeu.

**Plusieurs couleurs sans texture** : un `MeshPart` n'a qu'une `Color`. Pour
une chaise (assise grise, pied noir), découper le modèle **en pièces** dans
Blender (une pièce par couleur) et les exporter dans le même `.fbx` : Studio
crée un `MeshPart` par pièce, rangées dans un `Model`. Chaque pièce reçoit sa
couleur et son matériau.

### Alternative intégrée à Studio
Roblox a son propre modèle texte → 3D (*Cube 3D*, ouvert). L'**Assistant** de
Studio peut générer un maillage à partir d'une phrase, directement dans la
scène, sans passer par ComfyUI ni Blender. À essayer en premier pour les
objets simples. Les fonctions exactes évoluent :
vérifier dans l'Assistant de la version installée.

### Animations et sons : passer par les outils de Roblox
- **Animation** : une vidéo générée par IA ne sert à rien dans Roblox. Une
  animation Roblox, c'est des poses clés sur le squelette (R15) du personnage,
  comme un *Animation Clip* d'Unity. Outils : l'**Éditeur d'animation**
  (*Animation Editor*) de Studio, et sa capture d'animation depuis une vidéo
  ou la webcam. Un maillage sorti d'une IA n'a pas de squelette : il faut le
  rigger dans Blender avant de pouvoir l'animer.
- **Musique et effets sonores** : la **Boutique des créateurs** (*Creator
  Store*, onglet Audio de la Boîte à outils) contient beaucoup de sons et de
  musiques sous licence, utilisables gratuitement dans un jeu Roblox. Un son
  généré soi-même est importé comme un autre fichier et passe la
  **modération** avant d'être utilisable.
- **Licence** : avant de mettre dans le jeu une image, un modèle ou un son
  généré par IA, vérifier que la licence du modèle d'IA autorise l'usage
  commercial (le jeu peut rapporter des Robux).

### Utiliser des animations Mixamo
**Pas d'import direct** : un squelette Mixamo a ses propres os
(`mixamorig:Hips`, `mixamorig:Spine`…), alors qu'une animation pour les
avatars Roblox doit viser un squelette **R15** aux noms et à la hiérarchie
imposés (`LowerTorso`, `UpperTorso`, `LeftUpperArm`…). Studio ne fait pas la
correspondance tout seul : l'import d'août 2026 (« Animation Import
Improvements ») ajoute l'échelle, la pose de repos et le type de rig, mais
**aucun renommage d'os**. Importée telle quelle, une animation Mixamo arrive
vide ou inutilisable. Il faut **recibler** (*retargeting*) l'animation sur
un squelette R15 dans **Blender**. Côté Unity, c'est ce que fait le système
*Humanoid* (Avatar) automatiquement ; ici, on le fait à la main.

**1. Exporter un mannequin R15 depuis Studio** : onglet **Avatar** →
*Rig Builder* (R15, bloc), puis clic droit sur le mannequin →
**Exporter la sélection (Export Selection)** → fichier `.fbx`.

**2. Télécharger l'animation sur Mixamo** (mixamo.com, compte Adobe
gratuit) : format **FBX**, **30 images/s**, option **Sans peau (Without
Skin)** (seulement le squelette), et cocher **Sur place (In Place)** quand
elle existe : sinon le personnage avance pendant l'animation (gênant pour
les jumping jacks ou la cloche-pied de la manche 2).

**3. Recibler dans Blender** : importer les deux `.fbx`, puis transférer
l'animation du squelette Mixamo vers le squelette R15 avec une extension de
reciblage (gratuite : *Rokoko Studio Live*, panneau *Retargeting*, qui
associe les os automatiquement ; vérifier la liste des correspondances),
puis **cuire** (*bake*) l'animation sur le squelette R15.

**4. Exporter** depuis Blender le squelette R15 avec son animation, en `.fbx`.

**5. Importer dans Studio** : onglet **Avatar** → **Éditeur d'animation**
(*Clip Editor*), sélectionner un mannequin R15 → `⋯` → **Importer → Depuis
un fichier (From File)** → le `.fbx`. Dans la fenêtre d'options : **Type de
rig : R15**, **Échelle (Rig Scale)** si la taille ne correspond pas (Blender
travaille en mètres, 1 stud = 0,28 m).
- Mixamo produit **beaucoup d'images clés** : `⋯` → optimiser les images
  clés (*Optimize Keyframes*) pour alléger.
- Régler la **priorité `Action`** et la **boucle** si besoin (partie 13).
- `⋯` → **Publier sur Roblox (Publish to Roblox)** : on obtient
  l'`AnimationId`, à ranger dans `Constantes` comme les autres.

**À savoir**
- C'est le chemin décrit par la communauté (forum des développeurs Roblox),
  pas une procédure officielle : faire un premier essai avec une seule
  animation courte.
- **Licence** : les conditions d'Adobe autorisent l'usage des animations
  Mixamo dans un jeu, mais pas la revente ou la diffusion des fichiers
  bruts. À relire avant publication.
- L'animation publiée appartient au compte qui l'a publiée : elle ne se joue
  que dans les jeux de ce compte (partie 13).

Sources : [Import emotes (docs Roblox)](https://create.roblox.com/docs/avatar/emotes/import),
[Character bodies specifications](https://create.roblox.com/docs/avatar/character-bodies/specifications),
[Animation Import Improvements](https://devforum.roblox.com/t/animation-import-improvements/4775593),
[How do I import Mixamo animations onto Roblox Rigs?](https://devforum.roblox.com/t/how-do-i-import-mixamo-animations-onto-roblox-rigs/2828449),
[Need a guide on how to import an animation from Mixamo (2025)](https://devforum.roblox.com/t/need-a-guide-on-how-to-import-an-animation-from-mixamo-2025/3540028).

---

## 15. Manche 4 : dash et poussées

Besoin (`3C.md`, partie 4) : les candidats, **à pied**, se poussent sur une
plateforme au-dessus de la lave ; déplacement relatif à l'écran (M4-K5),
**dash avec temps de recharge** (`Espace` / `A` / bouton à l'écran) qui
percute et éjecte, chute dans la lave = éliminé. Caméra fixe : déjà gérée
(`CameraFixe`).

Décision du 2027-01-01 : **plus d'auto-tamponneuses** (complexité inutile).
Le personnage garde son déplacement normal ; tout passe par le dash et la
poussée calculée par le serveur.

### Étape 1 : la plateforme et la chute
- Plateforme circulaire **ancrée**, lave dessous (une `Part` ancrée, sans
  collision, matériau `Neon` ou `CrackedLava`).
- **Éliminer** : un script serveur vérifie à chaque `Heartbeat` la hauteur de
  chaque `HumanoidRootPart` ; sous le niveau de la plateforme moins quelques
  studs = éliminé. Plus fiable qu'un `Touched` sur la lave.

### Étape 2 : le dash (client)
`ContextActionService:BindAction` relie `Espace`, `A` de la manette **et
crée le bouton tactile** (3ᵉ argument à `true`) : les trois commandes de
M4-K3 en une ligne. Le saut est bloqué (`HauteurSaut = 0` dans
`ReglagesPersonnage`), `Espace` est libre.

Le dash : une **`LinearVelocity`** posée pendant 0,3 s sur la racine, qui
impose une vitesse (côté Unity : `rb.velocity` forcé pendant 0,3 s). Le
client est propriétaire de la physique de son personnage : il peut le faire
lui-même, sans passer par le serveur.
```lua
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")

local DUREE_DASH = 0.3
local VITESSE_DASH = 48      -- ≈ 3 × la vitesse de marche
local RECHARGE = 3

local joueur = Players.LocalPlayer
local dernierDash = -math.huge

local function dasher(_nomAction, etat, _entree)
	if etat ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if os.clock() - dernierDash < RECHARGE then
		return Enum.ContextActionResult.Sink   -- encore en recharge
	end
	local personnage = joueur.Character
	local racine = personnage and personnage:FindFirstChild("HumanoidRootPart")
	local humanoid = personnage and personnage:FindFirstChildOfClass("Humanoid")
	if racine == nil or humanoid == nil then
		return Enum.ContextActionResult.Sink
	end
	dernierDash = os.clock()

	-- Direction du déplacement, ou celle où regarde le personnage à l'arrêt (M4-K4)
	local direction = humanoid.MoveDirection
	if direction.Magnitude < 0.1 then
		direction = racine.CFrame.LookVector
	end
	direction = Vector3.new(direction.X, 0, direction.Z).Unit

	local attache = Instance.new("Attachment")
	attache.Parent = racine
	local poussee = Instance.new("LinearVelocity")
	poussee.Attachment0 = attache
	poussee.MaxForce = math.huge
	poussee.VectorVelocity = direction * VITESSE_DASH
	poussee.Parent = racine

	task.delay(DUREE_DASH, function()
		poussee:Destroy()
		attache:Destroy()
	end)
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("Dash", dasher, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
```
- `os.clock()` : un chronomètre en secondes ; la recharge compare l'heure
  du dernier dash à maintenant (côté Unity : `Time.time`).
- `MoveDirection` est déjà relatif à la caméra : avec la caméra fixe, haut
  de l'écran = haut de l'écran.
- La `LinearVelocity` impose aussi la vitesse verticale : pendant 0,3 s, le
  personnage ne tombe pas. Un dash raté au bord fait tomber juste après.
- Bouton tactile : `ContextActionService:SetPosition("Dash", UDim2...)` pour
  le placer à droite, à la place du bouton de saut.
- Ne relier l'action qu'en manche 4 (`UnbindAction("Dash")` sinon).

### `AssemblyLinearVelocity` ou `LinearVelocity` ?

| | `AssemblyLinearVelocity` | `LinearVelocity` |
|---|---|---|
| Nature | Une **propriété** d'une pièce : la vitesse actuelle de son assemblage | Un **objet** (une contrainte) qu'on ajoute, relié par un `Attachment` |
| Effet | **Une seule fois** : on change la vitesse à cet instant, puis la physique reprend la main | **À chaque pas de physique** : pousse pour **maintenir** la vitesse voulue, tant qu'il existe |
| Sur un personnage | Le `Humanoid` ramène la vitesse à la marche en quelques images : un dash très court | Tient tête au `Humanoid` pendant toute la durée voulue |
| Durée | Aucune | Jusqu'à `Destroy()` (ou `Enabled = false`) |
| Côté Unity | `rb.velocity = v` une fois | `rb.velocity = v` dans chaque `FixedUpdate`, ou un moteur |
| Réseau | **Non répliquée** : posée par le serveur sur un personnage de joueur, elle est sans effet | L'objet est répliqué : posé par le serveur, appliqué par l'ordinateur du joueur |

Pour le dash, `LinearVelocity` : l'élan dure exactement `DUREE`.

**Garder la gravité pendant le dash** : en mode `Vector` (par défaut avec
`VectorVelocity`), la vitesse verticale est aussi imposée (à 0 pour un dash
à plat : on ne tombe pas pendant le dash). Pour ne contrôler que le plan
horizontal, mode **`Plane`** :
```lua
elan.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
elan.PrimaryTangentAxis = Vector3.xAxis      -- axe X du monde
elan.SecondaryTangentAxis = Vector3.zAxis    -- axe Z du monde
elan.PlaneVelocity = Vector2.new(direction.X, direction.Z) * VITESSE
```
La vitesse verticale reste alors libre : un dash au-dessus du vide fait
tomber tout de suite.

### `LinearVelocity` : côté client ou côté serveur ?
Les deux marchent ; ce qui compte, c'est **quel ordinateur simule la pièce**
(son propriétaire réseau, partie 9). Pour un personnage de joueur, c'est
**l'ordinateur de ce joueur**.

| Cas | Où créer la `LinearVelocity` | Pourquoi |
|---|---|---|
| **Son propre dash** | **Client** | Effet immédiat, sans aller-retour réseau. L'objet reste sur ce client (pas répliqué), mais le **mouvement** l'est : les autres voient le dash |
| **Pousser un autre joueur** | **Serveur** | Un client ne peut rien poser sur le personnage d'un autre ; l'objet créé par le serveur est répliqué, et c'est l'ordinateur de la cible qui l'applique |
| Son propre dash, créé par le serveur | Possible, déconseillé | Décalage : le serveur reçoit la demande, crée l'objet, qui revient au client. Le dash part avec du retard |

Triche : un joueur contrôle déjà la physique de son propre personnage, donc
faire le dash côté client n'ouvre pas de nouvelle triche. Ce qui doit être
vérifié par le serveur, c'est ce qui touche **les autres** : la poussée (et
sa recharge).

### Étape 3 : la poussée du dash (serveur) — à prototyper en premier
Problème (partie 9, *network ownership*) : la **cible** est simulée par
**son propre** ordinateur. Si l'auteur du dash la pousse de son côté, la
cible ne le « sent » pas vraiment. Solution courante :
1. Le client prévient le serveur qu'il dashe (`RemoteEvent`
   `Dash:FireServer()`), le serveur vérifie la recharge.
2. Pendant les 0,3 s du dash, le serveur regarde à chaque `Heartbeat` si une
   autre racine est **à moins de quelques studs** de celle de l'auteur
   (plus fiable que `Touched`).
3. S'il y a choc, le serveur **pose une `LinearVelocity` dans la racine de la
   cible**, pour une courte durée. L'objet est **répliqué** à la cible, et
   c'est son ordinateur, propriétaire de sa physique, qui applique la
   poussée : elle part vraiment.
```lua
local Debris = game:GetService("Debris")

local function pousser(personnage, direction, vitesse, duree)
	local racine = personnage:FindFirstChild("HumanoidRootPart")
	if racine == nil then
		return
	end
	local attache = Instance.new("Attachment")
	attache.Parent = racine
	local poussee = Instance.new("LinearVelocity")
	poussee.Attachment0 = attache
	poussee.MaxForce = math.huge
	poussee.VectorVelocity = direction * vitesse
	poussee.Parent = racine
	Debris:AddItem(poussee, duree)   -- détruit automatiquement après `duree` secondes
	Debris:AddItem(attache, duree)
end
```
Les contacts simples (sans dash) se règlent tout seuls par la physique, en
plus doux.

**Poussée équitable** : une `LinearVelocity` **impose une vitesse**, quelle
que soit la masse du personnage. Un grand avatar (Rthro) est donc éjecté
aussi loin qu'un petit : pas besoin de corps de même poids pour tous.

### Le dash seul : un module client
Première étape retenue (2027-01-01) : **seulement l'action de dash**, côté
joueur. La poussée des autres (serveur) viendra plus tard.

**`src/client/Dash.luau`** (vérifié avec luau-lsp en `--!strict` et selene) :
- `Dash.demarrer()` relie `Espace`, `A` de la manette et un bouton tactile
  (`BindAction` avec `true`, titre posé par `SetTitle`) ;
- à l'appui : vérifie la recharge avec `os.clock()`, puis pose une
  `LinearVelocity` 0,3 s sur la racine, dans la direction de `MoveDirection`
  (ou du regard à l'arrêt), à plat ;
- `Dash.arreter()` fait `UnbindAction` (fin de manche) ;
- noms des pièces lus dans `Constantes` (`NOM_ROOTPART_PERSONNAGE`,
  `NOM_HUMANOID`).
- Branchement : `Dash.demarrer()` dans `GestionnaireJeu.client.luau`,
  seulement en manche 4.

Réglages de départ : durée 0,3 s, vitesse 48 studs/s, recharge 3 s.

Version du projet (`src/client/Modules/Dash.luau`, 2027-01-01) : direction =
regard du personnage (`LookVector` ramené à l'horizontale), `LinearVelocity`
en **mode `Plane`** (axes X et Z du monde, `RelativeTo = World`) pendant
`DUREE_PROPULSION` = 0,3 s à `VITESSE_PROPULSION` = 48 studs/s ; la gravité
continue d'agir. Recharge 1,5 s. Distance parcourue ≈ vitesse × durée
(48 × 0,3 ≈ 14 studs) : c'est ce couple qu'on règle.

**Mettre le dash dans `ReglagesPersonnage.luau` ?** Les **fonctions**, non ;
les **réglages**, oui.
- `ReglagesPersonnage` lit les réglages de la manche et les **applique sur le
  serveur** (`WalkSpeed`, saut). Le dash **lit les touches du joueur**
  (`ContextActionService`) et n'existe que **sur le client** (`LocalPlayer`,
  vaut `nil` sur le serveur). Deux rôles et deux côtés différents : les
  mélanger ferait un module dont une moitié ne marche que d'un côté.
- En revanche, **les réglages du dash sont des réglages de personnage par
  manche** : ils vont bien dans `ReglagesPersonnage`. Par exemple, attributs
  `DashActif` (booléen), `DureeDash`, `VitesseDash`, `RechargeDash` dans le
  dossier `ReglagesPersonnage` de chaque map, avec leurs valeurs par défaut
  dans `Constantes.DEFAUTS_REGLAGES_PERSONNAGE` (`DashActif = false`), et des
  fonctions `obtenirDashActif()`… Le module étant dans `Shared`, le client
  peut le lire. Dans `GestionnaireJeu.client.luau` :
  ```lua
  if ReglagesPersonnage.obtenirDashActif() then
  	Dash.demarrer()
  end
  ```
  Plus besoin d'écrire « manche 4 » dans le code : c'est la scène qui dit
  quelle manche a le dash.

Pour plus tard (collisions) : un `RemoteEvent` pour prévenir le serveur, qui
revérifie la recharge et pose la poussée sur les cibles proches (étape 3
ci-dessus).

### Tester à plusieurs dans Studio
Onglet **Test** → **Clients et serveurs (Clients and Servers)**, choisir
**2 joueurs**, puis **Démarrer** : Studio ouvre un serveur et deux fenêtres de
joueurs. Indispensable pour voir les poussées vues de chaque côté.

### Ordre de travail conseillé
1. Plateforme + lave + élimination par la hauteur.
2. Dash du joueur seul (`BindAction` + `LinearVelocity`).
3. **Poussée par le serveur, à deux joueurs** : c'est le point risqué.
4. Effets (son, secousse M4-C4), indicateur de recharge sur le bouton de
   dash.

### Pour référence : l'auto-tamponneuse (abandonnée)
Idée abandonnée le 2027-01-01 (complexité inutile). Ces notes restent
valables pour attacher un objet à un personnage ou comprendre un modèle de
la Boîte à outils.

#### Deux façons de faire une auto-tamponneuse

| | **A. Personnage « habillé » d'une voiture** (conseillé) | B. Vrai véhicule (`VehicleSeat`, roues, moteurs) |
|---|---|---|
| Principe | Le personnage marche normalement ; une carrosserie est **soudée** autour de lui | Le personnage s'assoit dans un véhicule physique qui roule |
| Contrôles | Ceux de Roblox, **gratuits** : clavier, stick, joystick mobile, relatifs à la caméra | Accélérer / tourner (conduite de voiture), contraire à M4-K5 |
| Difficulté | Faible | Élevée (réglage des roues, des moteurs, de la suspension) |
| Glisse (M4-P4) | Le `Humanoid` s'arrête net : à simuler plus tard si on la garde | Naturelle |

On part sur **A** : tout ce qui marche déjà (contrôles, caméra, réglages
`ReglagesPersonnage`) reste valable, et la glisse pourra venir plus tard.

#### Un « prefab » d'auto-tamponneuse tout fait ?
L'équivalent du prefab, dans Roblox, est un **`Model`** : on le range dans
`ServerStorage` et on le clone (`:Clone()`, comme `Instantiate`). Roblox n'en
fournit pas d'officiel pour une auto-tamponneuse, mais la **Boîte à outils
(Toolbox)** → **Modèles**, recherche « bumper car », en propose des gratuits,
faits par la communauté.

Précautions avant d'en utiliser un :
- **Scripts cachés** : les modèles gratuits contiennent souvent des scripts,
  parfois malveillants (« backdoors » qui donnent le contrôle du jeu à
  quelqu'un d'autre). Signes typiques : `require(` suivi d'un **nombre**,
  `getfenv`, `loadstring`. Dans l'Explorateur, déplier tout le modèle et
  **supprimer tous les scripts** : notre code est dans `src/`, de toute façon.
- **Conduite** : la plupart sont des véhicules à `VehicleSeat` (accélérer /
  tourner), pas notre conduite relative à l'écran (M4-K5). On ne garde que
  **la forme** (les pièces, les `MeshPart`), qui sert de carrosserie à
  souder sur le personnage (voir « Attacher une carrosserie au personnage »).
- **Pièces** : tout désancrer (`Anchored` décoché), sinon le personnage est
  figé une fois la carrosserie soudée ; vérifier la taille et la masse.

Autres sources : en faire une soi-même avec des blocs (quelques `Part`
suffisent pour un prototype), ou générer le modèle 3D (partie 14).

#### « Je m'assois dans le modèle sans aucun script » : l'objet `Seat`
Un modèle peut contenir un **`Seat`** (siège) : une `Part` spéciale dont le
**comportement est fourni par le moteur**, sans script. Quand un personnage
le touche, Roblox le **soude** au siège (un `Weld` nommé `SeatWeld` apparaît),
passe `Humanoid.Sit` à `true` et joue l'animation assise. Sauter le fait
descendre. Côté Unity : un composant tout fait, comme un `CharacterController`
qu'on n'a pas eu à programmer.

Variante **`VehicleSeat`** : en plus, elle lit les commandes du joueur assis
(propriétés `Throttle` et `Steer`, de -1 à 1) pour faire avancer un vrai
véhicule (moteurs, roues). C'est la conduite « voiture » (approche B).

Conséquence pour notre approche A (personnage qui marche, carrosserie soudée) :
un personnage **assis ne marche plus**. Pour garder les contrôles de
déplacement, désactiver le siège (propriété **`Disabled`** cochée) ou le
remplacer par une simple `Part`, et donner l'air assis avec une animation
(partie 13).

Trouvé dans la place : `Workspace > Rigged bumper car > Body > … > Seat`
(un `Seat`, pas un `VehicleSeat`), avec à côté une **`WeldConstraint`**. Les
deux travaillent ensemble :
- le **`Seat`** fait asseoir (comportement du moteur) ;
- la **`WeldConstraint`** **colle** le `Seat` (souvent invisible) à la pièce
  visible du siège, pour qu'il suive la voiture. Sans elle, le `Seat`, non
  ancré, tombe tout seul au sol : on ne peut plus s'asseoir **dans** la
  voiture, ce qui peut faire croire que c'était la soudure qui faisait
  asseoir.

Pour en avoir le cœur net : cocher **`Disabled`** sur le `Seat` en gardant la
`WeldConstraint` → plus personne ne s'assoit.

`WeldConstraint` en bref : soude deux pièces (`Part0`, `Part1`) dans leur
position actuelle, sans rien d'autre. Côté Unity : un `FixedJoint`.

#### Attacher une carrosserie au personnage
1. Construire un modèle `AutoTamponneuse` dans Studio (carrosserie,
   pare-chocs), le ranger dans `ServerStorage`.
2. Un script serveur, à chaque apparition en manche 4 (`CharacterAdded`) :
   clone le modèle, le place sur le `HumanoidRootPart`, le **soude** avec une
   `WeldConstraint` (`Part0` = la racine, `Part1` = la carrosserie), puis le
   range dans le personnage. Côté Unity : un enfant collé au `Rigidbody`
   par un `FixedJoint`.
3. **Même poids pour tous** (M4-P1) : mettre `Massless = true` sur les
   parties de l'avatar (sauf `HumanoidRootPart`) et donner sa masse à la
   carrosserie : un avatar Rthro ne pousse pas plus fort qu'un petit.
4. Pas d'`Anchored` sur la carrosserie (elle serait figée), `CanCollide`
   coché sur le pare-chocs : c'est lui qui touche les autres.

**Mise en pratique avec le modèle trouvé (« Rigged bumper car »)**

Dans Studio :
1. **Supprimer le `Seat`** et sa `WeldConstraint` (un personnage assis ne
   marche plus).
2. Ranger le modèle dans **`ServerStorage`**, le renommer `AutoTamponneuse`,
   et régler sa propriété **`PrimaryPart`** sur sa pièce `RootPart`. Le
   modèle est déjà « riggé » : chaque pièce est reliée à `RootPart` par un
   `Motor6D`, il suffit donc de souder `RootPart` au personnage.
3. Sur toutes les pièces : **`CanCollide` décoché** et **`Massless` coché**,
   sauf la carrosserie (`Body`) qui garde `CanCollide` (c'est elle qui touche
   les autres). Sinon les roues frottent au sol et le personnage est freiné,
   ou soulevé.
4. Deux **attributs** sur le modèle pour le régler sans toucher au code :
   `Decalage` (`Vector3`, position de la voiture par rapport à la racine du
   personnage, par exemple `0, -2, 0`) et `RotationY` (nombre, en degrés, si
   l'avant de la voiture ne regarde pas dans le même sens que le personnage).

Dans le code (module serveur, appelé sur `CharacterAdded` en manche 4) :
```lua
-- src/server/AutoTamponneuse.luau
local ServerStorage = game:GetService("ServerStorage")

local AutoTamponneuse = {}

function AutoTamponneuse.attacher(personnage: Model): ()
	local racine = personnage:WaitForChild("HumanoidRootPart", 5)
	local modele = ServerStorage:FindFirstChild("AutoTamponneuse")
	if racine == nil or not racine:IsA("BasePart") or modele == nil or not modele:IsA("Model") then
		warn("[AutoTamponneuse] racine du personnage ou modèle introuvable")
		return
	end

	local voiture = modele:Clone()
	-- GetAttribute ne sait pas quel type il renvoie : on le précise avec ::
	local decalage = (voiture:GetAttribute("Decalage") :: Vector3?) or Vector3.new(0, -2, 0)
	local rotationY = (voiture:GetAttribute("RotationY") :: number?) or 0

	-- 1. Placer la voiture autour du personnage AVANT de souder
	voiture:PivotTo(racine.CFrame * CFrame.new(decalage) * CFrame.Angles(0, math.rad(rotationY), 0))

	-- 2. Souder : la WeldConstraint garde la position relative actuelle
	local soudure = Instance.new("WeldConstraint")
	soudure.Part0 = racine
	soudure.Part1 = voiture.PrimaryPart
	soudure.Parent = racine

	-- 3. La voiture fait partie du personnage : détruite avec lui à sa mort
	voiture.Parent = personnage
end

return AutoTamponneuse
```
- **Placer puis souder** : une `WeldConstraint` fige la position **du moment**
  entre ses deux pièces. Souder d'abord, placer ensuite déplacerait aussi le
  personnage.
- `PivotTo` déplace tout le modèle d'un coup, autour de son point de pivot
  (celui de la `PrimaryPart`). Côté Unity : `transform.SetPositionAndRotation`
  sur le parent.
- Les pièces soudées ensemble forment **un seul assemblage** : elles ne se
  heurtent pas entre elles (le personnage ne cogne pas sa propre voiture).
- Rangée dans le personnage, la voiture suit sa **propriété réseau** : c'est
  l'ordinateur du joueur qui la simule, comme le reste de son personnage.
- Les jambes continuent l'animation de marche dans la voiture : une
  animation assise en priorité `Action` (partie 13) donne l'air assis.

## 16. Fiabiliser le code : analyse de types et linter

Luau n'a pas d'étape de compilation à lancer soi-même : Studio compile les
scripts au lancement, et une erreur n'apparaît qu'à ce moment-là (ou dans
l'Analyse de script). Pour vérifier le code **sur le PC, avant Studio**, deux
outils de la communauté, installés avec Rokit comme Rojo :

| Outil | Rôle | Côté C# / Unity |
|---|---|---|
| **luau-lsp** (`luau-lsp analyze`) | Vérification des **types** et des API Roblox (le plus proche d'un compilateur), **plus** le linter intégré à Luau | Roslyn : compilateur + analyseurs |
| **selene** | **Linter** : variables inutilisées, code suspect, fonctions obsolètes | Les analyseurs Roslyn / avertissements |

**luau-lsp, c'est quoi exactement ?** Un **serveur de langage** (*Language
Server*, LSP) : le programme qui donne à un éditeur comme VS Code
l'autocomplétion, les infobulles et les soulignements d'erreurs (côté Unity :
OmniSharp / Roslyn derrière Rider ou VS Code). Sa commande `analyze` fait la
même analyse en ligne de commande. Il contient **deux choses** :
- le **vérificateur de types** de Luau ;
- le **linter intégré à Luau** (règles `LocalUnused`, `LocalShadow`,
  `UnknownGlobal`, `DeprecatedApi`…), le même que la fenêtre **Analyse de
  script** de Studio.

selene, lui, n'est **qu'un linter**, avec ses propres règles, en partie
communes (variables inutilisées, masquées) et en partie différentes (règles
propres à Roblox comme `roblox_incorrect_color3_new_bounds`, complexité des
fonctions). Les deux se complètent ; `outils/verifier.py` fusionne les
doublons.

**luau-lsp seul suffirait-il ?** Ses règles se **règlent** (allumer /
éteindre dans `.luaurc`) mais on ne peut pas en **ajouter**. Test sur des
erreurs courantes, fichier sans `--!strict` :
```lua
local rouge = Color3.new(255, 0, 0)        -- selene : erreur, Color3.new prend 0 à 1 (Color3.fromRGB pour 0-255)
local taille = UDim2.new(0.5, 0)           -- selene : UDim2.new attend 4 nombres (UDim2.fromScale sinon)
if a > b then print(1) else print(1) end   -- selene : les deux branches sont identiques
if a then end                              -- selene : if vide
```
luau-lsp ne signale **aucune** des quatre ; selene les trouve toutes. On
garde donc les deux : selene attrape les pièges propres à Roblox, luau-lsp
les types et les `require`.

Les deux comprennent le mot-clé `const` (selene 0.31 et suivants).

Non retenu pour ce projet : **StyLua**, un formateur (met en forme le code de
façon identique partout, comme `dotnet format`).

### Installation (une fois)
```bash
cd ~/last-candidate
rokit add kampfkarren/selene
rokit add JohnnyMorganz/luau-lsp
```
Rokit ajoute chaque outil à `rokit.toml` (version figée, comme pour Rojo) et
demande de confirmer l'installation d'un outil nouveau.

### Configuration (fichiers à la racine du projet)
`selene.toml` :
```toml
std = "roblox"
```
La liste des API Roblox est téléchargée au premier lancement, puis mise à
jour toute seule (forcer : `selene update-roblox-std`).

Pour luau-lsp, deux fichiers **générés** (à ne pas versionner) :
```bash
curl -L -o globalTypes.d.luau https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau
rojo sourcemap default.project.json --output sourcemap.json
```
- `globalTypes.d.luau` : la description de toutes les classes Roblox
  (`Part`, `Humanoid`…), pour que luau-lsp les connaisse.
- `sourcemap.json` : le plan « fichier du PC → objet de Studio » de Rojo,
  pour que luau-lsp comprenne `script.Parent.Modules.Cameras.CameraFixe` ou
  `ReplicatedStorage.Shared.ConfigManche`. À régénérer quand on ajoute ou
  renomme un fichier.

### Vérifier
```bash
selene src
luau-lsp analyze --platform=roblox --definitions:@roblox=globalTypes.d.luau --sourcemap=sourcemap.json src
```
- luau-lsp ne connaît pas la scène : `workspace.Manche2` ou un attribut
  n'existent pas pour lui. D'où l'intérêt de `FindFirstChild` /
  `WaitForChild` et des noms rangés dans `Constantes`.
- Ces outils ne remplacent pas un test dans Studio : ils trouvent les
  erreurs d'écriture, pas les erreurs de logique.

### Faux positif connu de `rbx_check` : les annotations de type
Dans une liste de paramètres typés, `rbx_check` lit parfois l'annotation
comme un appel de méthode : `function lancerElan(racine: BasePart, ...)`
donne « `BasePart:BasePart n'existe pas` » (constaté le 2027-01-01, quand la
variable `racine` a déjà un type connu plus haut). Ce n'est **pas** une
erreur : luau-lsp et selene acceptent le code. Ne pas retirer l'annotation
pour faire taire `rbx_check`.

### Comment marche un linter, et régler ses règles
Un **linter** lit le code **sans l'exécuter** et le compare à une liste de
**règles** : chaque règle repère un motif suspect (variable jamais utilisée,
variable qui en masque une autre, `if` vide, fonction obsolète…). Il ne
prouve pas qu'un code est juste : il signale ce qui ressemble souvent à une
erreur. Côté Unity : les avertissements de Rider / Roslyn (« variable
assignée mais jamais utilisée »), qu'on règle dans un `.editorconfig`.

**Documentation de selene** : <https://kampfkarren.github.io/selene/>
(configuration : <https://kampfkarren.github.io/selene/usage/configuration.html> ;
une règle : `https://kampfkarren.github.io/selene/lints/<nom>.html`, par
exemple <https://kampfkarren.github.io/selene/lints/shadowing.html>).

**Régler selene** dans `selene.toml`, section **`[lints]`** :
```toml
std = "roblox"

[lints]
unused_variable = "warn"              # "allow" (éteinte), "warn" (avertissement), "deny" (erreur)
shadowing = "deny"                    # une variable qui en masque une autre devient une erreur
high_cyclomatic_complexity = "warn"   # éteinte par défaut : fonctions trop compliquées

[config]
high_cyclomatic_complexity = { maximum_complexity = 15 }   # option propre à une règle
```
- Chaque règle a un **nom** (celui affiché entre crochets :
  `warning[unused_variable]`) et un **niveau**. L'ancienne écriture `[rules]`
  marche aussi, mais la documentation utilise `[lints]`.
- ⚠️ selene **ne signale pas** un nom de règle inconnu : une faute de frappe
  (`if_same_cond` au lieu de `ifs_same_cond`) est ignorée sans message.
  Vérifier le nom sur la page de la règle.

**Les règles du projet** (`selene.toml`) : toutes écrites avec un niveau
explicite.
- **`deny` (erreur)**, presque toujours un vrai bug :
  - `constant_table_comparison`, `divide_by_zero`, `duplicate_keys` ;
  - `if_same_then_else`, `ifs_same_cond` ;
  - `incorrect_standard_library_use`, `mismatched_arg_count`,
    `type_check_inside_call`, `unbalanced_assignments` ;
  - `roblox_incorrect_color3_new_bounds`, `roblox_incorrect_roact_usage` ;
  - `suspicious_reverse_loop`, `undefined_variable`.
- **`warn` (avertissement)**, à examiner, parfois voulu :
  - `deprecated`, `empty_if`, `empty_loop`, `global_usage` ;
  - `high_cyclomatic_complexity` (seuil par défaut 40), `manual_table_clone`,
    `mixed_table`, `multiple_statements`, `parenthese_conditions` ;
  - `restricted_module_paths` (aucun chemin interdit défini pour l'instant) ;
  - `roblox_manual_fromscale_or_fromoffset`, `roblox_suspicious_udim2_new` ;
  - `shadowing`, `unscoped_variables`, `unused_variable`.

Avec `rbx_verifier` / `outils/verifier.py`, un `deny` compte comme **erreur**
(l'agent doit le corriger) et un `warn` comme avertissement.
- **Exception ponctuelle**, dans le code : `-- selene: allow(shadowing)` juste
  au-dessus d'une ligne ne vérifie plus cette règle pour l'instruction qui
  suit ; `--# selene: allow(shadowing)` en tête de fichier, pour tout le
  fichier. À réserver aux cas vraiment voulus.

**luau-lsp a ses propres règles** (`LocalUnused`, `LocalShadow`,
`ImportUnused`…), qui recoupent celles de selene. Elles se règlent dans un
fichier **`.luaurc`** (JSON) à la racine du projet, valable pour tous les
fichiers en dessous :
```json
{
	"lint": { "LocalShadow": false }
}
```
ou fichier par fichier avec `--!nolint LocalShadow` en première ligne. Le
commentaire `-- selene: allow(...)` n'a **aucun effet** sur luau-lsp : pour
faire taire une règle commune, il faut l'éteindre des deux côtés.

### Une règle « perso » : interdire `WaitForChild` sans délai ?
**Pas dans selene** : ses règles sont écrites en **Rust**, dans le code de
selene lui-même. Pas de système de plugins ni de règles en Lua ; en ajouter
une demande de modifier selene et de le recompiler.

Contourner par la bibliothèque standard (rendre le 2ᵉ argument obligatoire
dans un fichier `std` personnalisé) ne marche pas non plus en pratique : dans
la bibliothèque Roblox de selene (`~/.cache/selene/roblox.yml`), un objet
quelconque (`Instance`) accepte **n'importe quel appel** sans vérification.
selene ne sait pas que `ReplicatedStorage` ou `personnage` est un objet
Roblox précis, donc il ne regarderait presque aucun `WaitForChild`.

**La solution : une vérification maison dans `outils/verifier.py`**, qui
cherche les appels `:WaitForChild(...)` à un seul argument. C'est notre
script : on peut y ajouter les règles propres au projet.

### Ses propres règles : un script de vérification maison
Rien n'empêche d'écrire ses propres vérifications : c'est même la façon
normale d'avoir des règles propres au projet quand le linter ne les permet
pas. Le bon endroit est `outils/verifier.py`, déjà lancé par
`rbx_verifier` : chaque nouvelle règle est alors vue par l'agent sans rien
changer d'autre.

Principe : une fonction par règle, qui lit les fichiers `.luau` et renvoie
ses problèmes **au même format** que selene et luau-lsp (fichier, ligne,
colonne, gravité, source, message), puis on l'ajoute à la fusion :
```python
def regles_projet(cibles):
    resultats = []
    for fichier in fichiers_luau(cibles):          # parcourt les .luau des cibles
        for numero, ligne in enumerate(open(fichier, encoding="utf-8"), start=1):
            if "verifier: allow(attente_sans_delai)" in ligne:
                continue                           # exception voulue
            m = re.search(r":WaitForChild\(\s*[^,()]*\)", ligne)
            if m:
                resultats.append((relatif(fichier), numero, m.start() + 1, "avertissement",
                                  "projet attente_sans_delai",
                                  "WaitForChild sans délai : ajouter un délai, ex. WaitForChild(\"Nom\", 5)"))
    return resultats

# dans main() :
tous = fusionner([luau, selene, regles_projet(cibles)])
```
**Limite** : une règle par **expression régulière** lit le texte ligne par
ligne, sans comprendre le code. Elle se trompe sur un appel coupé sur
plusieurs lignes, ou sur un `WaitForChild(` écrit dans un commentaire ou un
texte. Suffisant pour des règles simples, avec un commentaire d'exception
pour les faux positifs. Pour des règles qui demandent de comprendre la
structure du code, il faudrait un vrai analyseur Luau (par exemple écrire la
règle en Rust dans selene, ou passer par une bibliothèque qui lit l'arbre
syntaxique) : beaucoup plus de travail.

Idées de règles maison pour le projet :
- `WaitForChild` sans délai (avertissement) ;
- `wait(`, `spawn(`, `delay(` (obsolètes : `task.wait`…) — déjà couvert par
  `rbx_check` et la règle selene `deprecated` ;
- un nom de la scène écrit en texte (`"Configuration"`, `"Manche"`) au lieu
  de passer par `Constantes`.

### Tout vérifier d'un coup : `outils/verifier.py`
```bash
python3 outils/verifier.py
```
Sans argument, vérifie tout `src/` ; sinon, donner un fichier ou un dossier
(`python3 outils/verifier.py src/client`). Le script régénère
`sourcemap.json`, lance selene et luau-lsp, fusionne leurs résultats (un même
problème vu par les deux n'apparaît qu'une fois) et affiche un résumé court :
```
✗ 1 erreur(s), 1 avertissement(s) (selene + luau-lsp)
- erreur src/shared/ConfigManche.luau:16:63 [luau-lsp TypeError + selene undefined_variable] Unknown global 'Constantes'; ...
```
Il ne montre que les fichiers demandés (luau-lsp analyse aussi les modules
chargés : leurs problèmes sont comptés à part, « ignoré(s) »). Code de sortie
0 sans erreur, 1 avec erreurs.

**Pour l'agent local** : le serveur MCP `rbx` (`~/roblox/rbx-api`) a un outil
**`rbx_verifier(path)`** qui lance ce script (chemin absolu). La méthode de
`.agent/AGENT.md` l'impose après `rbx_check`.

**Mode de vérification et nouveau solveur de types** : sans `--!strict` en tête
de fichier, luau-lsp (nouveau solveur, par défaut depuis 1.71) ne signale
presque que les variables inconnues ou inutilisées et les `require`
introuvables. Les vraies erreurs de types (`local x: number = "a"`) ne
ressortent qu'en `--!strict`. Les fautes de nom d'API (`part.Anchord`) sont
trouvées par `rbx_check` dans tous les cas.

Dans un éditeur (VS Code) : extensions *Luau Language Server* et *selene*, pour voir les mêmes erreurs en direct pendant la frappe.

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
| Configurer l'accès à GitHub avec une clé SSH                     | Partie 4     |
| Quel email mettre dans `ssh-keygen -C` ?                         | Partie 4     |
| Contrôles clavier, manette, mobile ; WASD sur clavier AZERTY ?   | Partie 7     |
| Mettre en place la caméra avec les réglages de la manche 1       | Partie 10    |
| Comment créer un script ?                                        | Partie 2     |
| Relecture du script caméra (erreur `index nil with 'Lerp'`)      | Partie 10    |
| Variables hors des fonctions = attributs ? Que fait `RunService` ? | Partie 11  |
| `RunService`, l'équivalent du `Update()` de Unity ?              | Partie 11    |
| Voir son script synchronisé dans Studio                          | Partie 2     |
| `StarterPlayerScripts` ou `StarterCharacterScripts` ?            | Partie 9     |
| Bloquer le saut                                                  | Partie 7     |
| Une place par manche, ou une seule place ?                       | Partie 1     |
| La caméra aurait-elle pu se régler sans script ?                 | Partie 10    |
| Script serveur pour bloquer le saut de tous les joueurs          | Partie 7     |
| Pourquoi `PlayerAdded` en plus de la boucle sur les joueurs ?    | Partie 7     |
| Un script est-il exécuté une seule fois ? (événements)           | Partie 11    |
| Que veut dire `_` dans `for _, joueur in ...` ?                  | Partie 11    |
| Les contrôles sont-ils définis par défaut chez les joueurs ?     | Partie 7     |
| ZQSD marche dans Studio mais pas les flèches                     | Partie 7     |
| Modifier les contrôles de Roblox pour que ← → déplacent          | Partie 7     |
| Régler les flèches sans script (paramètres Roblox) ?             | Partie 7     |
| Régler la vitesse de déplacement des personnages                 | Partie 7     |
| Faire ce réglage depuis l'éditeur (Attributes)                   | Partie 11    |
| Y a-t-il moyen de logger ?                                       | Partie 12    |
| Studio est en français : noms des menus ?                        | Partie 8     |
| `Infinite yield possible on ServerStorage:WaitForChild(...)`     | Partie 12    |
| Lecture d'une Sortie : Hello world en double, ContentId failed   | Parties 2, 12 |
| C'est quoi `ServerStorage`, `StarterPlayer`, `ServerScriptService` ? | Partie 9  |
| Tout sur `StarterPlayerScripts` et `StarterCharacterScripts`    | Partie 9     |
| `StarterCharacterScripts` = serveur et l'autre = client ?        | Partie 9     |
| Des scènes comme dans Unity ?                                    | Partie 1     |
| Quel est le bouton de saut standard à la manette ?               | Partie 7     |
| Caméra de côté façon jeu 2D : possible ?                         | Partie 10    |
| Pourquoi les poussées entre joueurs sont délicates (manche 4)    | Partie 9     |
| Caméra de la manche 2 : une fonction avec des `if`, ou une par manche ? | Partie 10 |
| Placer une caméra fixe à la main (repère, barre de commandes)    | Partie 10    |
| Écrire et utiliser un `ModuleScript`                              | Partie 11    |
| Les caméras par manche, ce sont des classes ?                    | Partie 11    |
| L'interface des caméras est-elle définie quelque part ? (types)  | Partie 11    |
| Où gère-t-on la manche lue par `GetAttribute("Manche")` ?        | Partie 10    |
| Différence entre `ReplicatedStorage` et `ServerStorage`          | Partie 9     |
| Que fait `camera.CFrame = repere.CFrame` ? (`CFrame`)           | Partie 10    |
| Comment créer le repère de caméra dans Studio ?                  | Partie 10    |
| Créer les scènes Manche1 et Manche2 (maquette en blocs)          | Partie 8     |
| Déplacer un objet verticalement                                  | Partie 8     |
| J'ai tourné le repère mais la caméra reste au ras du sol         | Partie 10    |
| Le repère a de la physique (non ancré) : il tombe                | Partie 10    |
| Les attributs d'un script comme des `[SerializeField]` ?         | Partie 11    |
| Régler la caméra avec des attributs, en direct                   | Partie 10    |
| Deux caméras (fixe, mobile) réglées par les attributs de chaque manche | Partie 10 |
| Le Model Manche2 est là mais pas son RepereCamera (streaming)    | Partie 10    |
| Comment récupérer l'attribut d'un script ?                       | Partie 11    |
| Relecture du chargeur de manche (« type invalide »), attributs en texte | Partie 11 |
| Activer / désactiver les autres manches par script               | Partie 1     |
| Ranger les manches dans ServerStorage par défaut ?               | Partie 1     |
| `ServerStorage` vaut `nil` dans mon script                        | Partie 12    |
| Une ressource partagée serveur / client pour la manche ?         | Partie 11    |
| Charger une Configuration créée dans ReplicatedStorage / Shared  | Partie 11    |
| La Configuration est dans Shared : comment l'atteindre ?         | Partie 11    |
| Bloquer les déplacements avant / arrière                         | Partie 7     |
| Gérer les autorisations de déplacement depuis ReglagesPersonnage | Partie 7     |
| Un simple paramètre pour bloquer un axe de déplacement ?         | Partie 7     |
| Script client qui filtre les déplacements selon les attributs   | Partie 7     |
| `filtrerDeplacement` n'est jamais appelé (WaitForChild bloquant) | Partie 12    |
| `WaitForChild("PlayerModule")` bloque à la ligne 18             | Partie 7     |
| `Attempted to call require with invalid argument(s)`            | Partie 12    |
| `PlayerModule` n'arrive jamais dans PlayerScripts                | Partie 7     |
| Ma Configuration dans Shared disparaît d'une session à l'autre   | Partie 2     |
| `humanoid:Move` filtré à zéro mais le personnage avance quand même | Partie 7   |
| `DevComputerMovementMode` sur le joueur, valeur `Scriptable`     | Partie 7     |
| « ConfigManche n'est pas un ModuleScript »                       | Partie 2     |
| Utiliser ConfigManche aussi depuis un script serveur ?           | Partie 11    |
| Dans Studio, tout est trop grand : comment réduire ?             | Partie 8, `ROBLOX_LINUX.md` |
| Interface et boutons d'action de la manche 2 : comment faire ?   | Partie 13    |
| Faire jouer une animation au personnage par bouton               | Partie 13    |
| Module accessible serveur et client : où le ranger, comment l'importer ? | Partie 11 |
| Une variable « globale » dans un module, lue par d'autres scripts ? | Partie 11 |
| Faire un modèle 3D (IA) et l'importer dans Studio               | Partie 14    |
| Animer un personnage et ajouter musique / sons générés par IA ? | Partie 14    |
| Plusieurs couleurs sur un modèle 3D importé (sans texture)      | Partie 14    |
| Mon bouton placé dans le UIListLayout n'est plus visible        | Partie 13    |
| Ancrer la barre d'interface comme dans Unity ?                   | Partie 13    |
| Quelles valeurs pour MinSize et MaxSize (UISizeConstraint) ?     | Partie 13    |
| Les boutons sont centrés mais pas la barre                       | Partie 13    |
| N'activer la barre qu'en manche 2 ; une ScreenGui, une Frame par manche | Partie 13 |
| Ranger les ScreenGui dans ServerStorage, puis dans StarterGui ?  | Partie 13    |
| Nommer la ScreenGui comme la manche pour la charger              | Partie 13    |
| GetChildren sur PlayerGui pour cacher les autres interfaces ?    | Partie 13    |
| Plusieurs GUI invisibles par défaut, activer celle de la manche ? | Partie 13    |
| PlayerGui, c'est un objet présent par défaut ?                   | Partie 13    |
| Comment attacher du code à un bouton ?                           | Partie 13    |
| Au clic, faire jouer au personnage l'animation du bouton         | Partie 13    |
| Reprendre des animations existantes plutôt que les créer ?       | Partie 13    |
| Un event pour demander l'animation (danse) d'un personnage ?     | Partie 13    |
| Exemple : récupérer le Humanoid et faire PlayEmote("dance")     | Partie 13    |
| PlayEmote("dance") ne marche pas : pourquoi ?                    | Partie 13    |
| Manche 4 : faire s'affronter les joueurs en auto-tamponneuses (abandonné) | Partie 15 |
| Un prefab d'auto-tamponneuse tout fait dans Roblox ?             | Partie 15    |
| Peut-on typer les variables en Luau ?                            | Partie 11    |
| Regrouper les constantes dans un seul endroit ?                  | Partie 11    |
| Un seul script client et un seul script serveur, le reste en modules ? | Partie 11 |
| Faire les require dans le script principal et passer les modules en paramètres ? | Partie 11 |
| Ajouter un « compilateur » et un linter au projet : quelles commandes ? (StyLua non retenu) | Partie 16 |
| Faire utiliser selene et luau-lsp par l'agent local (rbx_verifier) | Partie 16 |
| Comment marche un linter ? Personnaliser les règles              | Partie 16    |
| luau-lsp, c'est un linter ?                                      | Partie 16    |
| Si on règle les règles de luau-lsp, a-t-on besoin de selene ?   | Partie 16    |
| URL de la doc selene ; règles activées dans selene.toml          | Partie 16    |
| `PostSimulation:Connect` jamais atteint dans GestionnaireJeu    | Partie 11    |
| Une règle selene perso pour interdire WaitForChild sans délai ?  | Partie 16    |
| Dans un module, la « classe » construite n'a pas de type ?        | Partie 11    |
| Rendre le type d'une classe visible dans les autres modules      | Partie 11    |
| Une classe singleton qui n'est pas dans un module ?              | Partie 11    |
| Il y a de l'héritage en Luau ?                                   | Partie 11    |
| Ça marcherait de passer les modules en classes ?                 | Partie 11    |
| Rester en module : comment typer le module et ses utilisateurs ? | Partie 11    |
| Définir la signature (le type) directement dans le module ?      | Partie 11    |
| Exemple : caméras typées avec typeof, utilisées dans GestionnaireJeu | Partie 11 |
| `Players: Players` : un alias créé avec type ?                  | Partie 11    |
| Déclarer le type ailleurs ou dans le module, sans alias ?        | Partie 11    |
| `local X: CameraFixe = require(...)` en une ligne ?             | Partie 11    |
| Utiliser des animations Mixamo dans Roblox                       | Partie 14    |
| Prendre des animations dans la Boutique des créateurs (store) ?  | Partie 13    |
| Ajouter son propre script de vérification (règles maison) ?      | Partie 16    |
| Je m'assois dans l'auto-tamponneuse sans script : pourquoi ?     | Partie 15    |
| Le comportement assis vient-il de la WeldConstraint ?            | Partie 15    |
| Retrouver le déplacement avec le personnage attaché à l'auto     | Partie 15    |
| Manche 4 sans auto-tamponneuse : dash avec temps de recharge     | Partie 15    |
| Le script du dash seul, côté joueur                              | Partie 15    |
| rbx_check signale `BasePart:BasePart` sur un paramètre typé     | Partie 16    |
| Mettre les fonctions du dash dans ReglagesPersonnage.luau ?     | Partie 15    |
| Comment dit-on « module » en anglais ?                           | Partie 8     |
| Relecture d'activerDash : table nil, 0 est vrai, ordre de main  | Partie 11    |
| Manche 4 ne charge plus, message ContentId 203785492 : pourquoi ? | Partie 12    |
| Différence entre AssemblyLinearVelocity et LinearVelocity        | Partie 15    |
| LinearVelocity : côté client ou côté serveur ?                   | Partie 15    |
| Dash.luau passé en LinearVelocity mode Plane                     | Partie 15    |
