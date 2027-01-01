---
name: plannifier-script
description: À lire quand l'utilisateur décrit un script Roblox .client.luau ou .server.luau à créer ou à faire évoluer. Formalise un plan d'implémentation (décomposition des procédures du script en liste de points lisibles, sans code) avant de lancer le skill script-orchestrateur.
user-invocable: true
---

# Plannifier l'écriture d'un script Luau (.client.luau / .server.luau)

Ce skill sert à formaliser un **plan d'implémentation** pour un script Roblox client ou serveur, afin de faciliter ensuite son écriture via le skill `script-orchestrateur`.

## Déclenchement

Le skill est déclenché par un prompt de l'utilisateur décrivant le script à créer ou à faire évoluer (son rôle, les événements Roblox écoutés, les RemoteEvent utilisés, les modules appelés). Il s'applique **avant** le skill `script-orchestrateur` : ne jamais écrire le script sans plan validé.

## Contenu du plan

Le plan décompose les actions effectuées par les procédures du script sous forme d'une **liste de points lisibles, sans code** :

1. **En-tête** : rôle du script, son contexte (client ou serveur), son emplacement futur (`src/client` ou `src/server`).
2. **main** : la liste des actions effectuées par la fonction `main` (qu'elle appelle, quels événements elle branche), avec pour chaque action le ou les modules concernés.
3. **Procédures** : une section par procédure du script ; chaque section contient une liste de points décrivant ce que la procédure fait et le **nom du ou des modules appelés** pour chacune de ces actions.

Format du fichier de plan :

```markdown
# Plan du script <NomDuScript>.client.luau (ou .server.luau)

- Rôle : une phrase décrivant ce que fait le script.
- Contexte : client / serveur.
- Emplacement : src/<client|server>/<NomDuScript>.<client|server>.luau

## main

- point décrivant une action de main ;
- autre action, réalisée par le module <NomDuModule>.

## Procédure <nomProcedure>

- point décrivant une action ;
- point décrivant une autre action, réalisée par le module <NomDuModule> ;
- API Roblox éventuellement utilisée (à vérifier ensuite avec rbx_lookup).
```

Points à respecter :

- **Aucun code** dans le plan : uniquement des points simples et lisibles.
- **Toujours nominal les modules appelés** : chaque action décrit le ou les modules (`src/shared`) qui réalisent le travail ; le script lui-même ne garde que l'orchestration.
- Les noms des modules cités doivent exister dans `src/shared` ou être signalés comme « à créer » dans le plan.

## Stockage

- Enregistrer le plan dans `.agent/plan/<NomDuScript>.md` (un fichier par script, nommé comme le futur script).
- Ne jamais écrire le code du script pendant cette phase.

## Validation par l'utilisateur

1. Présenter le plan à l'utilisateur (chemin du fichier + résumé) et l'inviter à le relire.
2. Attendre une validation explicite ou des retours ; ajuster le plan jusqu'à validation.

## Après la validation

1. Lancer la commande `/compact` en laissant une note indiquant que **l'implémentation qui suit doit se référer au plan** écrit dans `.agent/plan/<NomDuScript>.md`.
2. Ensuite appeler le skill `script-orchestrateur` (`.agent/skills/script-orchestrateur/SKILL.md`) et écrire le script en suivant le plan validé.