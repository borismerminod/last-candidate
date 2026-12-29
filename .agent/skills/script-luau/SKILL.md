---
name: script-luau
description: À lire avant d'écrire un script serveur ou client Roblox (qui n'est pas un module). S'applique dès qu'on demande un nouveau Script/.server.luau ou LocalScript/.client.luau.
user-invocable: true
---

# Écrire un script serveur ou client Luau

Ce skill décrit comment écrire un script Roblox (serveur ou client) qui n'est pas un module dans ce projet. Le script est une couche d'orchestration mince : un petit nombre de fonctions à responsabilité unique, le reste du complexe étant délégué à un ou plusieurs modules.

## Conditions préalables obligatoires

1. **Le plan d'implémentation doit avoir été reçu au préalable.** Ne commence pas à écrire le script tant que l'utilisateur ne t'a pas fourni son plan (ce que fait le script, les événements Roblox écoutés, les RemoteEvent à utiliser, les modules appelés). S'il manque des informations, demande-les avant d'écrire.
2. Respecte les règles Roblox de `.agent/AGENT.md` (vérification des API avec `rbx_lookup`, `rbx_check` obligatoire, réponse courte, etc.).
3. Si la logique devient complexe, **créer ou demander un module** (voir le skill `module-luau`) plutôt que d'enrichir le script.

## Emplacement et nom du fichier

- **Extension uniquement `.luau`**, avec le suffixe adapté au contexte :
  - script serveur : `NomDuScript.server.luau` dans `src/server` ;
  - script client : `NomDuScript.client.luau` dans `src/client`.
- Le nom du fichier est en français, en PascalCase (ex. `ChargerManche.client.luau`, `ReglagesPersonnage.server.luau`).
- Placer le script dans le dossier du contexte correspondant (`src/server` ou `src/client`) ; ne pas le mettre dans `src/shared` (réservé aux modules, voir `module-luau`).

## Structure du script

Un script est une **orchestration** : il branche des événements, attend des enfants, fait appels à des services — mais il ne contient pas la logique complexe.

```luau
-- En-tête : une phrase décrivant le rôle du script et son contexte (serveur/client).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Modules = require(ReplicatedStorage:WaitForChild("Shared"))

-- Un petit nombre de fonctions locales, chacune à UNE seule responsabilité.
-- Noms en français, sans accents, verbaux (onChargeManche, onJoueurArrive...).

local function faireQuelqueChose(...)
	-- Déléguer au module toute logique complexe (boucles, calculs, état).
end

-- Connexions d'événements en bas du fichier, une par ligne lisible.
```

Points à respecter :

- **Une responsabilité par fonction** : si une fonction fait plus d'une chose (attendre ET calculer ET diffuser), la découper.
- **Logique complexe dans un ou plusieurs modules** (`src/shared`, voir le skill `module-luau`) : le script ne contient que l'orchestration (connexion d'événements, `WaitForChild`, appels de services, délégation aux modules).
- **Services** : `game:GetService("...")` en haut du fichier, jamais `game.Service`.
- **Tout en français** : noms de variables, de fonctions et de paramètres ; identifiants sans accents ni césures.
- **Indentation par tabulations.**
- **Pas de commentaires par défaut** : le skill `commenter-code` n'est appliqué que s'il est explicitement appelé pour la tâche.
- **Ne pas inventer d'API Roblox** : toute API utilisée doit avoir été vérifiée avec `rbx_lookup` (voir `.agent/AGENT.md`).
- **Suivre le plan d'implémentation reçu** : comportement décrit par l'utilisateur prime sur ce modèle ; ce skill fournit la forme, pas le fond.
- **Serveur fait foi, client demande** : la logique de jeu importante (points, dégâts, validation) vit dans le script serveur ; le client n'envoie que des demandes via `RemoteEvent`.

## Avant de terminer

- Passer le fichier écrit par `rbx_check` et corriger jusqu'à `✓` (voir `.agent/AGENT.md`).
- Créer uniquement le fichier demandé (et les modules demandés, le cas échéant).
- Réponse courte : chemin du fichier, une ou deux phrases, puis le résultat de `rbx_check`.