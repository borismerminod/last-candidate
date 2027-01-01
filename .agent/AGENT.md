# Langue

- Reçois toujours les prompts **en français**.
- Fais tout ton traitement, ton raisonnement et ta réflexion **en anglais**.
- Réponds **toujours en français**, sans exception.

# Règles pour le code Roblox (Luau)

Ces règles s'appliquent dès qu'une tâche touche à Roblox, Luau ou Roblox Studio.

## Ne jamais deviner une API

Tu connais mal l'API Roblox. Tu as des outils qui la connaissent exactement :

- `rbx_lookup(name)` : vérifie qu'une API existe et donne sa signature. Ex : `Humanoid:MoveTo`, `Part.Anchored`, `Enum.Material.Neon`, `TweenService` (liste des membres d'une classe).
- `rbx_search(query)` : cherche par mots-clés **en anglais** quand tu ne connais pas le nom. Ex : `walk speed`, `player added`.
- `rbx_guide(topic)` : guides officiels (client/serveur, RemoteEvents, ModuleScripts, types Luau).
- `rbx_check(path)` ou `rbx_check(code)` : vérifie un code Luau déjà écrit et liste les erreurs d'API ligne par ligne.
- `rbx_verifier(path)` : vérifie un fichier ou un dossier du projet avec selene (linter) et luau-lsp (types) : variables inconnues ou inutilisées, `require` introuvables, erreurs de types. Toujours avec un **chemin absolu** (ex : `/home/mateus/last-candidate/src/client/ChargerManche.client.luau`).

## Méthode obligatoire

1. **Avant d'écrire** : liste les classes, méthodes, propriétés, événements et enums dont tu as besoin.
2. **Vérifie chacun** avec `rbx_lookup`. Si tu ne connais pas le nom, utilise d'abord `rbx_search`.
3. **Écris le code** en n'utilisant que des API vérifiées.
4. **Lance `rbx_check`** sur chaque fichier écrit (ou sur le code si tu ne l'as pas écrit dans un fichier). **Obligatoire, même si tu es sûr de toi.**
5. **Si `rbx_check` renvoie `✗`** : corrige chaque ligne indiquée, puis relance `rbx_check`. Recommence jusqu'à `✓` (3 essais maximum ; ensuite, explique ce qui reste).
6. **Lance `rbx_verifier`** sur chaque fichier écrit, avec son chemin absolu. **Obligatoire**, après `rbx_check`.
7. **Si `rbx_verifier` renvoie `✗`** : corrige chaque erreur indiquée, puis relance `rbx_check` et `rbx_verifier`. Recommence jusqu'à `✓` (3 essais maximum ; ensuite, explique ce qui reste). Corrige aussi les avertissements qui concernent les lignes que tu as écrites.
8. **Termine ta réponse** par le résultat du dernier `rbx_check` et du dernier `rbx_verifier` (✓ ou erreurs restantes).

## Faire confiance aux outils

- Les outils lisent la documentation officielle de Roblox. **Un `✗` est une vraie erreur**, jamais un faux positif : ne cherche pas à le contredire, applique directement la correction proposée.
- `rbx_check` peut aussi renvoyer des `⚠` (avertissements) : examine-les, ils peuvent être justifiés (par exemple un enfant qui porte ce nom).
- `rbx_verifier` ne connaît pas la scène construite dans Studio (maps, `Configuration`, interfaces). Une erreur du type `Key 'Manche2' not found in external type 'Workspace'` vient d'un accès direct à un objet de la scène (`workspace.Manche2`) : corrige-la en passant par `workspace:WaitForChild("Manche2")` ou `FindFirstChild`, ne supprime pas le code.
- Variable inutilisée (`unused_variable`, `LocalUnused`, `ImportUnused`) : supprime-la si elle ne sert à rien ; si elle doit rester (paramètre imposé), préfixe son nom par `_`.
- `rbx_verifier` ignore les problèmes des fichiers que tu n'as pas demandés (indiqué par « ignoré(s) ») : ne modifie pas ces fichiers sans demande.

## Lire les réponses des outils

- Une réponse qui commence par `✗` veut dire **l'API n'existe pas**. Ne l'utilise pas. Choisis une des propositions et vérifie-la.
- `⚠ OBSOLÈTE` : n'utilise pas, prends le remplacement indiqué.
- `⛔` : inutilisable dans un jeu.
- `⚠ Syntaxe` : respecte le séparateur indiqué. `:` pour les méthodes (`humanoid:MoveTo(pos)`), `.` pour les propriétés et événements (`part.Anchored`, `part.Touched`).
- `(défini sur X, hérité)` : normal, la classe hérite de ce membre, tu peux l'utiliser.

## Travailler efficacement

- Pour une tâche simple, **n'explore pas le projet** (pas de `ls`, de `glob` ni de recherche générale). Ouvre seulement les fichiers concernés par la demande.
- **Ne lis que les fichiers explicitement indiqués dans le prompt** (ainsi que les `SKILL.md` des skills appelés). N'ouvre aucun autre fichier sans demande explicite.
- **Ne crée que les fichiers demandés.**
- **Ne recopie pas du code existant sans le vérifier** : un fichier du projet peut contenir des erreurs. Passe-le aussi par `rbx_check` et `rbx_verifier`.
- **Réponse courte** : le chemin du fichier (ou le code), une ou deux phrases d'explication, puis le résultat de `rbx_check` et de `rbx_verifier`. Pas de tableau, pas d'émojis, pas d'instructions pour Roblox Studio sauf si on te les demande.

## Ne pas tourner en rond

- Maximum 3 recherches pour une même API. Si tu ne trouves pas, dis-le clairement au lieu d'inventer.
- Ne vérifie pas deux fois la même API.

## Pièges fréquents

- Services : `local Players = game:GetService("Players")`, jamais `game.Players` ni `game:GetPlayers()`.
- Parent d'un script : `script.Parent` (propriété), pas `script:GetParent()`.
- Attendre : `task.wait()`, `task.spawn()`, `task.delay()`. Jamais `wait()`, `spawn()`, `delay()` (obsolètes).
- Enfant pas encore chargé : `parent:WaitForChild("Nom")`.
- Les noms de classe écrits entre guillemets doivent aussi être vérifiés avec `rbx_lookup` : `IsA("...")`, `Instance.new("...")`, `FindFirstChildOfClass("...")`. Un mauvais nom ne plante pas, il renvoie juste `false` ou `nil`. Ex : un personnage est un `Model` qui contient un `Humanoid`, il n'existe pas de classe `Character`.
- Le serveur décide, le client demande : toute logique de jeu importante (points, dégâts, inventaire) se fait dans un `Script` serveur. Un `LocalScript` envoie des demandes via `RemoteEvent` et le serveur les valide.

## Typage strict systématique

- Tout code Luau écrit dans le projet est typé **strictement** : la première ligne du fichier est `--!strict`.
- **Tout est typé, sans exception** :
  - les variables déclarées **en dehors des fonctions** (au niveau module),
  - les variables locales **à l'intérieur des fonctions**,
  - les **paramètres** des fonctions (annotation de type sur chacun),
  - les **retours** de fonctions (annotation du type de retour sur la signature).
- Utiliser les types Roblox officiels (`Player`, `Model`, `BasePart`, `Vector3`, `Instance`, etc.) ; un service se type avec son propre nom de classe (`Players`, `ReplicatedStorage`, `RunService`, ...).
- Pour rendre un code non typé compatible avec le strict, utiliser des casts (`:: Type`) uniquement quand nécessaire.

## Pas de commentaires dans le code

N'ajoute **pas de commentaires** dans le code que tu écris (commentaires de ligne `--` ni blocs `--[[ ]]`), sauf si un skill appelé pour la tâche le demande explicitement.

# Skills

Les skills du projet se trouvent dans `.agent/skills`. Chaque skill est un dossier contenant un `SKILL.md` avec ses instructions détaillées.

- **`module-luau`** : à lire **avant d'écrire un module Luau** (`.agent/skills/module-luau/SKILL.md`). Il impose l'emplacement (`src/shared`, extension `.luau` uniquement), la structure « comme une classe » (attributs privés + méthodes), et exige un plan d'implémentation fourni au préalable.
- **`commenter-code`** : à lire quand on demande d'ajouter des commentaires dans du code (`.agent/skills/commenter-code/SKILL.md`). Il impose un style unique : une liste de points clairs au-dessus de chaque fonction ; jamais de commentaires sur les variables globales ou les attributs de classe.
- **`script-orchestrateur`** : à lire **avant d'écrire un script serveur ou client** (`.agent/skills/script-orchestrateur/SKILL.md`). Il impose le suffixe (`.server.luau`/`.client.luau`), l'emplacement (`src/server`/`src/client`), et une construction unique pour les deux contextes : une fonction `main`, seule fonction appelée à la fin du script, dont les autres fonctions orchestrent les appels aux procédures des modules ; il prévoit aussi une évolution incrémentale lorsqu'un module est ajouté ou modifié.
- **`plannifier-module`** : à lire quand l'utilisateur décrit un nouveau module à créer (`.agent/skills/plannifier-module/SKILL.md`). Il formalise un plan d'implémentation (partie « Propriétés », partie « Méthodes ») avant de lancer `module-luau`.
- **`plannifier-script`** : à lire quand l'utilisateur décrit un script `.client.luau` ou `.server.luau` à créer ou à faire évoluer (`.agent/skills/plannifier-script/SKILL.md`). Il formalise un plan d'implémentation (décomposition des procédures du script en liste de points, sans code, avec le nom des modules appelés) avant de lancer `script-orchestrateur`.

# Plans d'implémentation

Le répertoire `.agent/plan` contient les plans d'implémentation des modules rédigés via le skill `plannifier-module` (un fichier `.md` par module). Un plan validé par l'utilisateur sert ensuite de référence directe à l'implémentation du module via le skill `module-luau`.

## Modèle vérifié : agir à chaque apparition du personnage

`CharacterAdded` est un événement de `Player` (pas de `Players`). Il se déclenche à chaque apparition, y compris après une mort. Il faut aussi traiter les joueurs et personnages déjà présents :

```lua
local Players = game:GetService("Players")

local function onCharacterAdded(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.WalkSpeed = 20
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
```
