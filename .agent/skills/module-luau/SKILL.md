---
name: module-luau
description: À lire avant d'écrire un module Luau pour ce projet Roblox. S'applique dès qu'on demande un nouveau module (factorisation de chargement de configuration, camera, réglages, etc.). Déclenché soit par l'utilisateur qui explique son plan d'implémentation, soit par l'agent à la suite du skill plannifier-module (plan validé dans .agent/plan).
user-invocable: true
---

# Écrire un module Luau

Ce skill décrit comment écrire un module Luau dans ce projet. Le modèle de référence est `src/client/Cameras/CameraFixe.luau`.

## Conditions préalables obligatoires

1. **Le plan d'implémentation doit avoir été reçu au préalable**, sous l'une de ces deux formes :
   - fourni directement par l'utilisateur dans son prompt ;
   - rédigé par l'agent via le skill `plannifier-module` et **validé par l'utilisateur** (plan stocké dans `.agent/plan/<NomDuModule>.md`).
   Ne commence pas à écrire le module tant que le plan n'existe pas et n'est pas validé. S'il manque des informations, demande-les avant d'écrire.
2. Respecte les règles Roblox de `.agent/AGENT.md` (vérification des API avec `rbx_lookup`, `rbx_check` obligatoire, réponse courte, etc.).

## Emplacement et nom du fichier

- **Extension uniquement `.luau`** : jamais `.lua`, jamais `.luau.txt`.
- **Placer le module dans `src/shared`** par défaut (code utilisé côté client et serveur). Ne le placer ailleurs (ex. `src/client`) que si l'utilisateur l'a explicitement demandé.
- Le nom du fichier est en français, en PascalCase (ex. `ConfigManche.luau`, `ReglagesPersonnage.luau`).

## Structure du module (comme une classe)

Un module Luau fonctionne un peu comme une classe : il possède des **attributs** (état privé au niveau du module) et des **méthodes** (fonctions du tableau module). Suis exactement le plan ci-dessous :

```luau
-- En-tête : une phrase décrivant le rôle du module, puis les paramètres
-- attendus (noms, types) en commentaire.

-- Valeurs utilisées quand on ne fournit pas l'attribut
local DEFAUTS = {
	-- attribut = valeur par défaut,
}

-- Attributs privés du module (état interne, initialisé à nil ou vide)
local attributPrive = nil

local MonModule = {}

-- Méthodes : une fonction par méthode, toutes préfixées par le nom du
-- tableau module. Commentaire court d'une ligne au-dessus de chacune.
function MonModule.configurer(attributs)
	-- Revenir aux valeurs par défaut puis appliquer les attributs reçus,
	-- en ne gardant que ceux dont le type correspond (typeof).
end

function MonModule.demarrer()
	-- Remettre l'état à zéro avant (ré)utilisation.
end

function MonModule.mettreAJour(_dt)
	-- Cœur du module ; utiliser les attributs privés et les paramètres.
end

return MonModule
```

Points à respecter :

- **Tout en français** : noms de variables, de fonctions, de paramètres et commentaires.
- **État privé au niveau du module** (variables `local` au-dessus du tableau), pas de classe ni d'`Object` : le tableau module fait office de « classe », les méthodes l'accèdent via closures.
- **`DEFAUTS` + `table.clone`** pour les paramètres : on repart toujours des défauts avant d'appliquer les valeurs reçues, et on ne garde que les valeurs dont le type correspond à celui du défaut (`typeof(valeur) == typeof(DEFAUTS[nom])`).
- **Méthodes nommées en français**, courtes et verbales (`configurer`, `demarrer`, `mettreAJour`, `definirRepere`…). Pas d'accents ni de césures dans les identifiants.
- **Indentation par tabulations**, comme les autres fichiers du projet.
- **`return MonModule`** à la fin, rien d'autre après.
- **Ne pas inventer d'API Roblox** : toute API utilisée (services, instances, événements) doit avoir été vérifiée avec `rbx_lookup` (voir `.agent/AGENT.md`).
- **Suivre le plan d'implémentation reçu** : méthodes, attributs et comportement décrits par l'utilisateur priment sur ce modèle ; ce skill fournit la forme, pas le fond.

## Avant de terminer

- Passer le fichier écrit par `rbx_check` puis par `rbx_verifier` (chemin absolu) et corriger jusqu'à `✓` pour les deux (voir `.agent/AGENT.md`).
- Créer uniquement le fichier demandé.
- Réponse courte : chemin du fichier, une ou deux phrases, puis le résultat de `rbx_check` et de `rbx_verifier`.

## Étape suivante obligatoire : commenter le module

Une fois le module écrit et validé par `rbx_check` et `rbx_verifier` :

1. Lancer la commande `/compact` en laissant une note indiquant que **l'étape qui suit est l'application du skill `commenter-code` au module `src/shared/<NomDuModule>.luau`** (cette commande est tapée par l'utilisateur ; la lui demander).
2. Ensuite appeler le skill `commenter-code` (`.agent/skills/commenter-code/SKILL.md`) en lui indiquant précisément quel module commenter (`src/shared/<NomDuModule>.luau`).