# Plan du module Dash

- Rôle : surcharger l'action de saut du joueur pour la remplacer par une action de dash (propulsion dans la direction regardée), avec cooldown.
- Emplacement : src/client/Modules/Dash.luau

## Propriétés

- Le joueur auquel le module est associé (instance Player) ;
- La date (timestamp) du dernier dash effectué, utilisée pour le cooldown ;
- Constante : la vitesse de propulsion du dash (nombre, fixée dans le module) ;
- Constante : le temps de recharge entre deux dashes en secondes (nombre, fixée dans le module) ;
- Le lien de saut du joueur ( objet ContextActionService) qui a été bindé, pour pouvoir être débindé proprement à l'arrêt.

## Méthodes

### demarrer()
- rôle : bind l'action de dash sur le bouton de saut du joueur pour activer la surcharge ;
- récupère le ContextActionService et bind une action nommée (ex. "Dash") sur le bouton de saut (Binding.KeyCode.Space ou binding tactile selon la plateforme), en remplacement du saut par défaut ;
- initialise la date du dernier dash à une valeur telle que le premier appui soit immédiat ;
- API Roblox : ContextActionService:BindAction.

### arret()
- rôle : unbind l'action de dash et remettre le saut par défaut ;
- appelle ContextActionService:UnbindAction avec le nom de l'action bindée dans demarrer ;
- réinitialise l'état interne (date du dernier dash, lien de saut).

### surAction()
- rôle : appelée au moment de l'appui sur le bouton de saut ; point d'entrée de l'action de dash ;
- vérifie le cooldown : compare la date du dernier dash au temps actuel (os.clock ou DateTime) ; si le temps de recharge n'est pas écoulé, ne fait rien ;
- sinon enregistre la nouvelle date du dernier dash et déclenche la propulsion via la méthode propulser.

### propulser()
- rôle : projette le personnage du joueur dans la direction actuelle (celle où il regarde) ;
- récupère la direction actuelle du joueur (LookVector du HumanoidRootPart, ou direction de la caméra pour les déplacements) ;
- applique au HumanoidRootPart une vélocité linéaire dans cette direction, de magnitude égale à la constante de vitesse de propulsion ;
- API Roblox : LinearVelocity ou impulse via AssemblyLinearVelocity, selon la vérification rbx_lookup.