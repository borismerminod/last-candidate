---
name: script-orchestrateur
description: À lire avant d'écrire un script Roblox .client.luau ou .server.luau. Ces scripts partagent la même construction : une fonction main, seule fonction appelée à la fin du script, dont les autres fonctions orchestrent les appels aux procédures des modules partagés. Déclenché par l'utilisateur pour un nouveau script ou pour intégrer un nouveau module (ou un module modifié) dans un script existant.
user-invocable: true
---

# Écrire un script orchestrateur Luau (.client.luau / .server.luau)

Ce skill décrit comment écrire un script Roblox client ou serveur dans ce projet. Les deux contextes ont **exactement la même construction** : le script est une couche d'orchestration mince qui délègue tout le travail aux modules de `src/shared`.

## Conditions préalables obligatoires

1. **Le plan d'implémentation doit avoir été reçu au préalable**, sous l'une de ces deux formes :
   - fourni directement par l'utilisateur dans son prompt ;
   - rédigé par l'agent via le skill `plannifier-script` et **validé par l'utilisateur** (plan stocké dans `.agent/plan/<NomDuScript>.md`).
   Ne commence pas à écrire le script tant que le plan n'existe pas et n'est pas validé. S'il manque des informations, demande-les avant d'écrire.
2. Respecte les règles Roblox de `.agent/AGENT.md` (vérification des API avec `rbx_lookup`, typage strict systématique, réponse courte, etc.).
3. **Toute logique complexe vit dans un module** (`src/shared`, voir le skill `module-luau`). Si une fonction du script a besoin de plus que de la délégation, créer ou demander un module plutôt que d'enrichir le script.

## Emplacement et nom du fichier

- **Extension uniquement `.luau`**, avec le suffixe adapté au contexte :
  - script serveur : `NomDuScript.server.luau` dans `src/server` ;
  - script client : `NomDuScript.client.luau` dans `src/client`.
- Le nom du fichier est en français, en PascalCase (ex. `GestionnaireJeu.client.luau`, `GestionnaireJeu.server.luau`).
- Ne jamais placer un script dans `src/shared` (réservé aux modules, voir `module-luau`).

## Structure du script

Un script est une **orchestration** : il se compose d'une fonction `main`, seule fonction appelée à la fin du script. Les autres fonctions locales existent uniquement pour appeler les procédures des modules et leur permettre de faire leur travail. Le script ne contient aucune logique complexe.

```luau
--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = require(ReplicatedStorage:WaitForChild("Shared"))
local MonModule = require(Modules:WaitForChild("MonModule"))

-- Une fonction par besoin d'orchestration : chacune à UNE seule
-- responsabilité, se contentant d'appeler les procédures du ou des modules.

local function faireQuelqueChose(joueur: Player)
	MonModule.configurer({...})
	MonModule.demarrer()
end

local function main()
	-- Seule fonction appelée à la fin du script. Elle orchestre les
	-- autres fonctions, dans l'ordre imposé par le plan d'implémentation.
end

main()
```

Points à respecter :

- **`main` est la seule fonction appelée à la fin du script** : un simple appel `main()` (ou `task.spawn(main)` si le plan l'exige). Aucun autre appel de fonction au niveau du fichier, hormis les connexions d'événements imposées par le plan.
- **Une fonction = une responsabilité** : chaque fonction locale orchestre un besoin unique (réagir à un événement, lancer un module, brancher des connexions). Si une fonction doit faire plus d'une chose, la découper.
- **Les fonctions appellent les procédures des modules** : le script ne contient ni boucles complexes, ni calculs, ni état ; tout cela appartient aux modules (`src/shared`, voir `module-luau`).
- **`main` appelle les fonctions** dans l'ordre du plan d'implémentation ; il peut aussi brancher les événements Roblox (`PlayerAdded`, `CharacterAdded`, `RemoteEvent.OnClientEvent`...) en connectant les fonctions appropriées.
- **Services** : `game:GetService("...")` en haut du fichier, jamais `game.Service`.
- **Tout en français** : noms de variables, de fonctions et de paramètres ; identifiants sans accents ni césures.
- **Typage strict systématique** : `--!strict` en première ligne du fichier ; toutes les variables (au niveau module et dans les fonctions), les paramètres et les retours typés (voir `.agent/AGENT.md`).
- **Indentation par tabulations**, comme les autres fichiers du projet.
- **Pas de commentaires par défaut** : le skill `commenter-code` est appelé à la suite (voir « Étape suivante obligatoire »).
- **Ne pas inventer d'API Roblox** : toute API utilisée doit avoir été vérifiée avec `rbx_lookup` (voir `.agent/AGENT.md`).
- **Suivre le plan d'implémentation reçu** : comportement décrit par l'utilisateur prime sur ce modèle ; ce skill fournit la forme, pas le fond.
- **Serveur fait foi, client demande** : la logique de jeu importante (points, dégâts, validation) vit dans le script serveur ; le client n'envoie que des demandes via `RemoteEvent`.

## Évolution incrémentale

Les scripts évoluent beaucoup. Lorsqu'un nouveau module est ajouté ou qu'un module existant est modifié, on rappelle ce skill pour une intervention **minimale** :

1. Ajouter la fonction qui appelle les procédures du module écrit ou modifié.
2. Modifier `main` pour appeler cette fonction au bon endroit.
3. Ne pas restructurer le reste du script ; ne toucher qu'aux fonctions concernées.

## Avant de terminer

- Passer le fichier écrit par `rbx_check` puis par `rbx_verifier` (chemin absolu) et corriger jusqu'à `✓` pour les deux (voir `.agent/AGENT.md`).
- Créer uniquement le fichier demandé (et les modules demandés, le cas échéant).
- Réponse courte : chemin du fichier, une ou deux phrases, puis le résultat de `rbx_check` et de `rbx_verifier`.

## Étape suivante obligatoire : commenter le script

Une fois le script écrit et validé par `rbx_check` et `rbx_verifier` :

1. Lancer la commande `/compact` en laissant une note indiquant que **l'étape qui suit est l'application du skill `commenter-code` au script `<src/client|src/server>/<NomDuScript>`** (cette commande est tapée par l'utilisateur ; la lui demander).
2. Ensuite appeler le skill `commenter-code` (`.agent/skills/commenter-code/SKILL.md`) en lui indiquant précisément quel script commenter.