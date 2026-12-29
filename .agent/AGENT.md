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

## Méthode obligatoire

1. **Avant d'écrire** : liste les classes, méthodes, propriétés, événements et enums dont tu as besoin.
2. **Vérifie chacun** avec `rbx_lookup`. Si tu ne connais pas le nom, utilise d'abord `rbx_search`.
3. **Écris le code** en n'utilisant que des API vérifiées.
4. **Lance `rbx_check`** sur chaque fichier écrit (ou sur le code si tu ne l'as pas écrit dans un fichier). **Obligatoire, même si tu es sûr de toi.**
5. **Si `rbx_check` renvoie `✗`** : corrige chaque ligne indiquée, puis relance `rbx_check`. Recommence jusqu'à `✓` (3 essais maximum ; ensuite, explique ce qui reste).
6. **Termine ta réponse** par le résultat du dernier `rbx_check` (✓ ou erreurs restantes).

## Faire confiance aux outils

- Les outils lisent la documentation officielle de Roblox. **Un `✗` est une vraie erreur**, jamais un faux positif : ne cherche pas à le contredire, applique directement la correction proposée.
- `rbx_check` peut aussi renvoyer des `⚠` (avertissements) : examine-les, ils peuvent être justifiés (par exemple un enfant qui porte ce nom).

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
- **Ne recopie pas du code existant sans le vérifier** : un fichier du projet peut contenir des erreurs. Passe-le aussi par `rbx_check`.
- **Réponse courte** : le chemin du fichier (ou le code), une ou deux phrases d'explication, puis le résultat de `rbx_check`. Pas de tableau, pas d'émojis, pas d'instructions pour Roblox Studio sauf si on te les demande.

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

## Pas de commentaires dans le code

N'ajoute **pas de commentaires** dans le code que tu écris (commentaires de ligne `--` ni blocs `--[[ ]]`), sauf si un skill appelé pour la tâche le demande explicitement.

# Skills

Les skills du projet se trouvent dans `.agent/skills`. Chaque skill est un dossier contenant un `SKILL.md` avec ses instructions détaillées.

- **`module-luau`** : à lire **avant d'écrire un module Luau** (`.agent/skills/module-luau/SKILL.md`). Il impose l'emplacement (`src/shared`, extension `.luau` uniquement), la structure « comme une classe » (attributs privés + méthodes), et exige un plan d'implémentation fourni au préalable.
- **`commenter-code`** : à lire quand on demande d'ajouter des commentaires dans du code (`.agent/skills/commenter-code/SKILL.md`). Il impose un style unique : une liste de points clairs au-dessus de chaque fonction ; jamais de commentaires sur les variables globales ou les attributs de classe.
- **`script-luau`** : à lire **avant d'écrire un script serveur ou client** (`.agent/skills/script-luau/SKILL.md`). Il impose le suffixe (`.server.luau`/`.client.luau`), l'emplacement (`src/server`/`src/client`), un script d'orchestration mince avec des fonctions à responsabilité unique, et la délégation de la logique complexe à un ou plusieurs modules.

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
