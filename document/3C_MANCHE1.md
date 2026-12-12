# 3C — Manche 1 : La candidature

> Document de travail, complété au fur et à mesure. Structure reprise de la
> partie « Les 3C » du modèle `GDD_Model.odt`.
> Concept de référence : `GAME_CONCEPT.md`, partie 4 (Manche 1).

| C | Question du modèle | État |
|---|---|---|
| **Caméra** | Que voit le joueur ? Où est la caméra, quel type de vue ? | 🟡 Proposition à valider |
| **Contrôles** | Comment le joueur interagit avec le jeu, quelles actions ? | 🟡 Proposition à valider |
| **Character** | Que joue-t-on, quelles actions peut-il effectuer ? | 🟡 Proposition à valider |

Légende : ⚪ à faire · 🟡 proposition à valider · 🟢 validé · ✅ testé en jeu

---

## Rappel de la manche

16 candidats dans une arène. Des boutons de candidature apparaissent à
différents endroits ; il faut courir pour les récupérer. À la fin du
temps imparti, les moins bons scores sont éliminés.

Ce que les 3C doivent servir :
- **Trouver vite** le prochain bouton à aller chercher.
- **Y arriver avant les autres** : course et trajectoire.
- **Rester lisible** malgré 16 personnages au même endroit.

---

## 1. Caméra

### 1.1 Intention

Une **caméra aérienne qui suit chaque joueur**. Elle doit permettre à chacun :
1. **de se repérer** : savoir où il est dans l'arène et se retrouver parmi
   les 16 candidats ;
2. **de localiser facilement les boutons de candidature**, y compris ceux qui
   viennent d'apparaître.

Règle d'équité : **tous les joueurs voient la même surface d'arène**. Personne
ne doit pouvoir dézoomer plus loin que les autres pour repérer les boutons
avant eux.

### 1.2 Ce que voit le joueur

- **Type de vue** : 3D, vue plongeante de trois quarts (entre la vue de
  dessus et la vue à la 3e personne).
- **Placement** : au-dessus et en arrière du personnage, elle le suit dans
  ses déplacements.
- **Orientation fixe** : la caméra regarde toujours dans la même direction.
  Le haut de l'écran correspond toujours au même côté de l'arène (« nord »).
  Le joueur garde ainsi la même carte mentale du lieu toute la manche.
- **Cadrage** : le personnage du joueur au centre, avec autour de lui une
  zone assez grande pour voir les boutons proches et les adversaires qui
  arrivent.

```
 Vue de côté

   caméra ●
           \
            \   distance ≈ 55 studs
   hauteur   \
   ≈ 48       \
   studs       \ 60°
   ─────────────☺──────────────►  nord = haut de l'écran
     recul ≈ 28
```

### 1.3 Comportement

| Règle | Détail | Pourquoi |
|---|---|---|
| Suit le joueur | La caméra suit le personnage sur le plan horizontal (X et Z) | Le joueur reste au centre de l'action |
| Hauteur fixe | La hauteur de la caméra ne suit pas celle du personnage (ou très peu) | Image stable, même si le personnage est bousculé ou monte une marche |
| Mouvement doux | Elle rattrape le personnage avec un léger retard | Image plus agréable, moins saccadée |
| Pas de rotation | Le joueur ne peut pas tourner la caméra | Repères stables, touches toujours dans le même sens |
| Zoom fixe | Pas de zoom à la molette ni au pincement | Équité : même surface visible pour tous |
| Recalage immédiat | À l'apparition, la caméra se place directement sur le personnage, sans glisser | Éviter un travelling à travers la map |

**Conséquence sur les contrôles** : Roblox déplace le personnage par rapport à
la caméra. Avec une caméra fixe, « avancer » = monter à l'écran, quel que soit
l'endroit où regarde le personnage. Voir partie 2.

### 1.4 Réglages de départ (à calibrer en test)

| Paramètre | Valeur de départ | Effet si on augmente |
|---|---|---|
| Angle de plongée | 60° | Plus proche de la vue de dessus : moins de perspective, moins de masquage entre joueurs, mais relief moins lisible et ambiance moins 3D |
| Distance caméra → personnage | 55 studs | On voit plus d'arène, les personnages sont plus petits |
| Champ de vision (`FieldOfView`) | 50° (défaut Roblox : 70°) | Image plus large mais plus déformée sur les bords |
| Vitesse de rattrapage | 10 | La caméra colle plus au personnage (moins de douceur) |

Avec ces valeurs, sur un écran 16:9, on voit environ **90 studs de large**,
**40 studs devant** le personnage et **23 studs derrière** (estimation, un
personnage Roblox mesure environ 5 studs).

⚠️ **Asymétrie de la vue plongeante** : on voit plus loin vers le haut de
l'écran que vers le bas. Un bouton à 30 studs au sud peut être hors champ alors
qu'un bouton à 30 studs au nord est visible. Pistes si c'est gênant en test :
augmenter l'angle (65–70°) ou viser un point légèrement au-dessus du
personnage pour le remonter au centre de la zone visible.

Ces valeurs dépendent de la **taille de l'arène**, encore à définir (voir 1.8).
Décision C4 : l'écran doit montrer **environ un tiers de la surface de
l'arène**. Surface visible ≈ 90 × 63 ≈ 5 700 studs², donc une arène d'environ
17 000 studs², soit de l'ordre de **130 × 130 studs**. Si l'arène est plus
grande, on augmente la distance de la caméra.

### 1.5 Se retrouver parmi les 16 candidats

La caméra centre toujours le joueur, mais à 16 dans une mêlée il faut un signe
en plus. Pistes (visibles **uniquement par le joueur concerné**) :
- un **contour lumineux** autour de son personnage (`Highlight`) ;
- un **cercle au sol** sous ses pieds, de sa couleur ;
- une petite étiquette « TOI » au-dessus de la tête.

À arbitrer avec la partie Character (apparence imposée ou avatar libre).

### 1.6 Localiser les boutons

La caméra ne montre qu'une partie de l'arène. Pour les boutons hors champ :
- **Indicateurs au bord de l'écran** : une flèche sur le bord, dans la
  direction du bouton, de la couleur de son type.
- **Repère vertical** sur les boutons importants (faisceau lumineux,
  particules) : visible même quand le bouton est en bordure d'image ou caché
  derrière des joueurs.
- **Signal d'apparition** : son et/ou flash au moment où un bouton apparaît.

Pour éviter de surcharger l'écran, ne pas tout signaler : par exemple,
indicateurs uniquement pour les boutons **prioritaires** et **urgents**.

### 1.7 Moments particuliers

| Moment | Proposition |
|---|---|
| Annonce du présentateur (début) | Plan d'ensemble de l'arène, puis la caméra descend sur le joueur au départ du chrono. Montre la disposition des lieux à tout le monde. |
| Pendant la manche | Caméra aérienne décrite ci-dessus |
| Fin du chrono | À définir : plan d'ensemble pour l'annonce des éliminés ? |
| Joueur éliminé | Dépend du mode spectateur, point ouvert du concept (`GAME_CONCEPT.md`, partie 7) |

### 1.8 Contraintes pour la scène (level design)

- **Pas de plafond** au-dessus de l'aire de jeu (ou plafond masqué), et pas
  d'éléments hauts entre la caméra et les joueurs : une caméra scriptée ne
  contourne pas les obstacles, elle filme à travers.
- **Le nord (haut de l'écran) est le côté `-Z` de la map** : la caméra est
  placée côté `+Z` et regarde vers `-Z`.
- Les murs et décors hauts sont plutôt à placer **côté nord** (en haut de
  l'écran) : au sud, ils masqueraient les joueurs.
- **Taille de l'arène** à fixer : elle détermine la part de l'arène visible
  à l'écran et donc l'utilité des indicateurs hors champ.

### 1.9 Plateformes

- **PC, mobile, console** : même caméra partout, aucune commande de caméra à
  apprendre.
- **Mobile** : jouer en paysage. Vérifier en test que les personnages et les
  boutons restent lisibles sur un petit écran (sinon, réduire la distance
  sur mobile, sans voir plus d'arène que sur PC).

### 1.10 Décisions à prendre

| # | Question | Proposition | Statut |
|---|---|---|---|
| C1 | Orientation fixe ou rotation libre par le joueur ? | Fixe | 🟢 Validé |
| C2 | Zoom réglable par le joueur ? | Non (équité) | 🟢 Validé |
| C3 | Angle de plongée : 3/4 (≈ 60°) ou quasi vue de dessus (≈ 80°) ? | 3/4 vers 60°, ajustable jusqu'à 70° en test | 🟢 Validé |
| C4 | Part de l'arène visible : toute l'arène, une moitié, un tiers ? | Environ un tiers de l'arène + indicateurs hors champ | 🟢 Validé |
| C5 | Quels boutons signalés hors champ ? Les fausses candidatures aussi ? | Prioritaires et urgents seulement | 🟡 Ouvert |
| C6 | Comment se reconnaître dans la foule ? | Contour (`Highlight`) + cercle au sol | 🟡 Ouvert |
| C7 | Plan d'ensemble au début de la manche ? | Oui | 🟡 Ouvert |

### 1.11 Mise en œuvre

Script côté client (`src/client/`), caméra en `Scriptable`, mise à jour à
chaque image. Notions, squelette et pièges : `ROBLOX_FAQ.md`, partie 10.

---

## 2. Contrôles

### 2.1 Intention

**Une seule action : se déplacer.** Pour récupérer un bouton de candidature,
il suffit de **marcher dessus** : aucune touche à presser. Pas de saut, pas de
sprint, pas de commande de caméra.

Pourquoi : la manche se comprend en quelques secondes (pilier *Simplicité*),
et aucune plateforme n'a d'avantage, puisqu'il n'y a ni réflexe de touche ni
combinaison à maîtriser. Tout se joue sur le placement et la trajectoire.

### 2.2 Commandes par plateforme

| Plateforme | Se déplacer | Récupérer un bouton |
|---|---|---|
| **Ordinateur** (clavier) | `W` `A` `S` `D` (= `Z` `Q` `S` `D` sur clavier AZERTY) ou les 4 flèches (K6) | Marcher dessus |
| **Ordinateur** (souris) | *Click to Move* si le joueur l'a choisi dans ses paramètres Roblox | Marcher dessus |
| **Manette** (ordinateur, Xbox, PlayStation) | Stick gauche | Marcher dessus |
| **Téléphone / tablette** | Joystick virtuel, fixe ou dynamique selon les paramètres du joueur | Marcher dessus |

Roblox fournit ces trois modes de contrôle. Il détecte tout seul une manette
branchée, et le joueur peut passer du clavier à la manette en cours de partie.

### 2.3 Sens des déplacements

Les déplacements suivent **l'écran**, pas le personnage : haut (`W`, stick ou
joystick vers le haut) = monter à l'écran = aller vers le nord de l'arène.
C'est possible parce que la caméra ne tourne jamais (décision C1). Le
personnage se tourne tout seul dans la direction où il marche.

### 2.4 Commandes Roblox par défaut à désactiver

| Commande par défaut | Pourquoi la retirer | Piste de réglage |
|---|---|---|
| **Saut** (`Espace`, bouton `A` de la manette, bouton à l'écran sur mobile) | Une seule action (K2) | `StarterPlayer.CharacterJumpHeight = 0` (ou réglage par script si les manches partagent la même place, voir `ROBLOX_FAQ.md` partie 7) ; le bouton de saut disparaît alors sur mobile |
| **Rotation et zoom de la caméra** (clic droit, molette, stick droit, deux doigts sur mobile) | Caméra fixe (C1, C2) | Déjà réglé : la caméra en `Scriptable` ignore ces commandes |
| **← → qui tournent la caméra** | La caméra ne tourne pas : ← → doivent déplacer le personnage (K6) | Script client qui ajoute les flèches au déplacement (`ROBLOX_FAQ.md` partie 7) |

**Laissé au choix du joueur** (paramètres Roblox, `Échap` → *Settings*) :
mode de déplacement à la souris (*Click to Move*), type de joystick mobile,
*Shift Lock*. Les propriétés `DevComputerMovementMode`,
`DevTouchMovementMode` de `StarterPlayer` restent sur `UserChoice` et
`EnableMouseLockOption` reste activé (K3, K5). À vérifier en test : le
comportement du *Shift Lock* avec la caméra `Scriptable`.

### 2.5 Récupérer un bouton

- **Au contact** : dès que le personnage touche le bouton, il est déclenché.
  C'est le **serveur** qui le détecte et compte les points, pour éviter la
  triche.
- Conséquence : on déclenche aussi une **fausse candidature** en marchant
  dessus. L'éviter est une affaire de trajectoire.
- **Retour immédiat** indispensable, puisqu'il n'y a pas de touche : son,
  effet visuel, « +1 » au-dessus du personnage.
- Points de règle à trancher plus tard (Core gameplay, pas Contrôles) : deux
  joueurs qui arrivent en même temps, bouton qui disparaît une fois pris ou
  reste un moment.

### 2.6 Équité et confort

- **Même vitesse** pour tout le monde, quelle que soit la plateforme.
- Clavier : 8 directions. Stick et joystick : toutes les directions. La
  différence est faible sur une arène ouverte ; à surveiller en test si des
  couloirs étroits sont ajoutés.
- **Mobile** : le pouce cache le bas à gauche de l'écran. Ne rien afficher
  d'important à cet endroit (score, indicateurs hors champ).

### 2.7 Décisions

| # | Question | Décision | Statut |
|---|---|---|---|
| K1 | Combien d'actions ? | Une seule : se déplacer | 🟢 Validé |
| K2 | Saut ? | Non, le saut est désactivé | 🟢 Validé |
| K3 | Joystick mobile fixe ou dynamique ? | Au choix du joueur (paramètres Roblox) | 🟢 Validé (révisé) |
| K4 | Comment récupérer un bouton ? | En marchant dessus (contact) | 🟢 Validé |
| K5 | Désactiver *Shift Lock* et *Click to Move* ? | Non, laissés au choix du joueur | 🟢 Validé |
| K6 | Flèches du clavier ? | Les 4 flèches déplacent le personnage, comme `ZQSD` | 🟢 Validé |

---

## 3. Character

### 3.1 Qui joue-t-on ?

Un **employé qui postule à un emploi** : un candidat parmi 16, tous à la
poursuite de la même offre « trop belle pour être vraie ».

### 3.2 Capacités

| Capacité | Détail |
|---|---|
| **Se déplacer** | Marcher dans toutes les directions, à vitesse constante (voir 3.4) |
| **Activer un bouton de postulation** | Automatique, en passant dessus (K4) |

Et rien d'autre : pas de saut (K2), pas de sprint, pas d'attaque, pas de
poussée. Le personnage ne peut **ni mourir ni être blessé** pendant la manche.

### 3.3 Apparence

- Chaque joueur **garde son avatar Roblox** (visage, corps, cheveux), pour
  rester reconnaissable.
- Le jeu lui ajoute une **tenue de bureau** par-dessus : par exemple
  cravate, badge « CANDIDAT », CV ou porte-documents à la main. Le thème du
  recrutement se lit au premier coup d'œil.
- **Pas de nom au-dessus de la tête** : en vue de dessus à 16, les noms se
  chevaucheraient et cacheraient les boutons. Les noms et scores sont dans le
  tableau à l'écran.
- **Se reconnaître** : signe visible uniquement par le joueur concerné
  (décision C6, encore ouverte). C'est d'autant plus nécessaire que les
  personnages peuvent se superposer (voir 3.5).

### 3.4 Gabarit et vitesse

| Paramètre | Valeur de départ | Remarque |
|---|---|---|
| Vitesse de marche (`WalkSpeed`) | 16 studs/s (défaut Roblox) | Arène de ≈ 130 studs : ≈ 8 s pour la traverser, ≈ 11 s en diagonale. À calibrer avec la fréquence d'apparition des boutons |
| Hauteur de saut (`JumpHeight`) | 0 | K2 |
| Taille de l'avatar | Identique pour tous (proposition) | Les avatars Roblox n'ont pas tous la même taille : un grand avatar toucherait les boutons de plus loin |

### 3.5 Rapport aux autres candidats

- **Les candidats se traversent** : aucune collision entre personnages. Pas
  de blocage, pas d'anti-jeu (rester planté sur un bouton pour en barrer
  l'accès).
- La compétition se joue donc uniquement sur **la course** : qui arrive le
  premier sur le bouton.
- À trancher dans le Core gameplay : que se passe-t-il quand deux candidats
  arrivent sur un bouton dans la même fraction de seconde ? (Le serveur verra
  forcément un contact avant l'autre.)

### 3.6 Activer un bouton

- Pour que ce soit équitable quelle que soit la forme de l'avatar
  (accessoires, grands chapeaux, ailes…), seul le **centre du personnage**
  compte : le bouton se déclenche quand la `HumanoidRootPart` entre dans sa
  zone, pas quand un accessoire l'effleure (proposition).
- **Réaction du personnage** (piste) : « +1 » qui s'envole au-dessus de lui,
  petite animation de joie sur une candidature prioritaire, animation
  dépitée sur une fausse candidature.

### 3.7 Pistes de mise en œuvre

| Besoin | Piste |
|---|---|
| Se traverser | Groupes de collision (*Collision Groups*) : mettre tous les personnages dans un groupe qui ne collisionne pas avec lui-même. Côté serveur |
| Pas de nom au-dessus de la tête | Propriétés `NameDisplayDistance` et `HealthDisplayDistance` de `StarterPlayer` à 0 |
| Tenue de bureau | Ajouter des accessoires au personnage à son apparition (`CharacterAdded`). Côté serveur, pour que tout le monde les voie |
| Pas de saut | `StarterPlayer.CharacterJumpHeight` à 0, ou `JumpHeight` à 0 sur le `Humanoid` par un script serveur si la manche 3 (obby) est dans la même place |
| Vitesse réglable | Constante `VITESSE_MARCHE` dans le script serveur des réglages du personnage (`humanoid.WalkSpeed`) ; calibrage en direct pendant un test via *Properties* du `Humanoid` |
| Taille identique | Réglages d'avatar du jeu (*Game Settings → Avatar*) |

### 3.8 Décisions

| # | Question | Décision | Statut |
|---|---|---|---|
| P1 | Qui joue-t-on ? | Un employé qui postule à un emploi | 🟢 Validé |
| P2 | Quelles capacités ? | Se déplacer et activer un bouton (en passant dessus) | 🟢 Validé |
| P3 | Apparence ? | Avatar du joueur + tenue de bureau ajoutée par le jeu | 🟢 Validé |
| P4 | Collisions entre candidats ? | Non, ils se traversent | 🟢 Validé |
| P5 | Nom au-dessus de la tête ? | Non, seulement dans le tableau | 🟢 Validé |
| P6 | Vitesse ? | 16 studs/s pour commencer | 🟡 Proposition |
| P7 | Taille d'avatar identique pour tous ? | Oui | 🟡 Proposition |
| P8 | Qu'est-ce qui déclenche un bouton ? | Le centre du personnage (`HumanoidRootPart`) | 🟡 Proposition |

---

## Journal des décisions

| Date | Décision |
|---|---|
| 2026-12-07 | Caméra aérienne qui suit le joueur (intention de départ) |
| 2026-12-07 | C1 : orientation fixe, le joueur ne tourne pas la caméra |
| 2026-12-07 | C2 : zoom fixe, identique pour tous |
| 2026-12-07 | C3 : vue plongeante de 3/4, angle de départ 60° |
| 2026-12-07 | C4 : environ un tiers de l'arène à l'écran, indicateurs pour les boutons hors champ |
| 2026-12-07 | K1 : une seule action, se déplacer (clavier, manette, joystick virtuel) |
| 2026-12-07 | K2 : pas de saut en manche 1 (concept corrigé) |
| 2026-12-07 | K3 : joystick mobile dynamique, imposé à tous |
| 2026-12-07 | K4 : un bouton se déclenche quand le personnage marche dessus |
| 2026-12-07 | K3 révisé, K5 : les modes de déplacement restent au choix du joueur ; seul le saut est imposé (bloqué) |
| 2026-12-07 | K6 : les flèches ← → déplacent le personnage au lieu de tourner la caméra |
| 2026-12-07 | P1, P2 : un employé qui postule ; capacités : se déplacer, activer un bouton |
| 2026-12-07 | P3 : avatar du joueur + tenue de bureau ajoutée par le jeu |
| 2026-12-07 | P4 : les candidats se traversent (concept corrigé) |
| 2026-12-07 | P5 : pas de nom au-dessus de la tête |
