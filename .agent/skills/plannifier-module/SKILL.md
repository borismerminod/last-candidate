---
name: plannifier-module
description: À lire quand l'utilisateur décrit un module Luau à créer. Formalise un plan d'implémentation (propriétés + méthodes) avant de lancer le skill module-luau.
user-invocable: true
---

# Plannifier l'écriture d'un module Luau

Ce skill sert à formaliser un **plan d'implémentation** pour un module Luau, afin de faciliter ensuite son écriture via le skill `module-luau`.

## Déclenchement

Le skill est déclenché par un prompt de l'utilisateur décrivant le module à créer (son rôle, ses données, ses comportements). Il s'applique **avant** le skill `module-luau` : ne jamais écrire le module sans plan validé.

## Contenu du plan

Chaque plan est composé de deux parties :

1. **Propriétés** : une liste à puces décrivant les propriétés du module. Le nom exact n'est pas obligatoire ; une description claire suffit (ex. « la vitesse de marche, un nombre par défaut à 16 »).
2. **Méthodes** : une liste à puces, **une méthode par point**. Chaque méthode est décrite sous forme de points simples et lisibles, **sans code** : rôle de la méthode, paramètres attendus (noms et types, en français), comportement attendu, API Roblox éventuellement utilisées.

Format du fichier de plan :

```markdown
# Plan du module <NomDuModule>

- Rôle : une phrase décrivant ce que fait le module.
- Emplacement : src/shared/<NomDuModule>.luau

## Propriétés

- <description de la propriété 1>
- <description de la propriété 2>

## Méthodes

### <nomMethode>(<paramètres>)
- rôle de la méthode ;
- comportement attendu (points simples, sans code) ;
- API Roblox utilisée (si applicable, à vérifier ensuite avec rbx_lookup).
```

## Stockage

- Enregistrer le plan dans `.agent/plan/<NomDuModule>.md` (un fichier par module, nommé comme le futur module).
- Ne jamais écrire le code du module pendant cette phase.

## Validation par l'utilisateur

1. Présenter le plan à l'utilisateur (chemin du fichier + résumé) et l'inviter à le relire.
2. Attendre une validation explicite ou des retours ; ajuster le plan jusqu'à validation.

## Après la validation

1. Lancer la commande `/compact` en laissant une note indiquant que **l'implémentation qui suit doit se référer au plan** écrit dans `.agent/plan/<NomDuModule>.md`.
2. Ensuite appeler le skill `module-luau` (`.agent/skills/module-luau/SKILL.md`) et écrire le module en suivant le plan validé.