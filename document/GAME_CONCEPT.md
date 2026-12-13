# THE LAST CANDIDATE

> Un Battle Royale multijoueur satirique sur le monde du recrutement.
> **Plateforme :** Roblox · **Joueurs :** 16 par partie · **Gagnant :** 1 seul

---

## 1. Pitch

16 candidats s'affrontent pour décrocher **un seul poste**.

Ils traversent un processus de recrutement complètement absurde, découpé en quatre épreuves. À chaque étape, les moins performants sont éliminés. Le dernier candidat encore en lice remporte la partie… et décroche le job.

Le jeu détourne avec humour les codes du recrutement classique (candidature, entretien RH, test technique, entretien final) en les transformant en épreuves **compétitives, physiques et décalées**.

---

## 2. Piliers de design

| Pilier | Ce que ça signifie concrètement |
|---|---|
| **Simplicité** | Chaque manche se comprend en quelques secondes, sans tutoriel. |
| **Action** | Déplacements, sauts, réflexes et interactions physiques avant tout. |
| **Variété** | Chaque étape du recrutement propose une mécanique de jeu différente. |
| **Compétition** | Les joueurs sont en permanence en concurrence pour éviter l'élimination. |
| **Humour** | Détourner les codes du recrutement pour créer des situations absurdes. |

---

## 3. Déroulement d'une partie

```
16 candidats
   │
   ▼
Manche 1 – La candidature        (collecte de points)        → élimination des derniers
   │
   ▼
Manche 2 – L'entretien RH        (reproduction d'actions)    → élimination des derniers
   │
   ▼
Manche 3 – Le test technique     (parcours d'obstacles)      → élimination des derniers
   │
   ▼
Manche 4 – L'entretien avec le boss (auto-tamponneuses)      → dernier debout
   │
   ▼
1 gagnant : il décroche le poste !
```

**Règle générale :** à la fin de chacune des trois premières manches, les candidats ayant le plus faible score sont éliminés. La quatrième manche est une élimination directe (dernier survivant).

**Organisation technique :** les 4 manches se jouent dans **une seule place** Roblox, sans téléportation entre elles. Caméra, contrôles et map changent par script selon la manche en cours. (Un éventuel lobby séparé reste à décider, voir partie 7.)

---

## 4. Les manches

### Manche 1 – La candidature

**Thème :** postuler à une offre d'emploi trop belle pour être vraie.
**Objectif :** récolter un maximum de points en récupérant des boutons de candidature.
**Mécanique principale :** course et collecte.

**Déroulement**
1. Les joueurs apparaissent dans une arène.
2. Un présentateur annonce une offre d'emploi particulièrement prestigieuse.
3. Des boutons de candidature apparaissent progressivement à différents endroits de l'arène.
4. Les candidats courent pour les récupérer (il suffit de passer dessus) et accumuler des points. Pas de saut dans cette manche.
5. À la fin du temps imparti, les candidats ayant le moins de points sont éliminés.

**Types de boutons**

| Bouton | Effet |
|---|---|
| **Candidature classique** | +1 point |
| **Candidature prioritaire** | Rapporte davantage de points |
| **Candidature urgente** | Apparaît temporairement puis disparaît |
| **Fausse candidature** | Piège : fait perdre des points |

**Intentions de design :** la répartition des points d'apparition dans l'arène doit forcer les déplacements et créer des courses entre joueurs vers les boutons les plus rentables. Les candidats se traversent : la compétition se joue sur la vitesse et la trajectoire, pas sur la bousculade.

---

### Manche 2 – L'entretien RH

**Thème :** l'entretien RH où il faut « rentrer dans le moule ».
**Objectif :** reproduire correctement les actions effectuées par le recruteur.
**Mécanique principale :** mémoire / réflexes (type « Jacques a dit »).

**Déroulement**
1. Un personnage représentant les RH, sur une estrade, réalise une action.
2. Les candidats doivent la reproduire dans le temps imparti, en cliquant sur le **bouton d'action** correspondant (6 au choix) : leur personnage joue alors l'animation.
3. Chaque action correctement reproduite rapporte **1 point**.
4. À la fin de l'épreuve, les joueurs ayant le moins de points sont éliminés.

**Actions possibles** (6, liste arrêtée le 2026-12-12, voir `3C.md`)
- S'asseoir
- Danser
- Sauter à cloche-pied
- Applaudir
- Faire des jumping jacks
- Faire un 6/7

Position neutre : debout, en idle.

**Courbe de difficulté** — le temps de réaction diminue au fil de l'épreuve :

| Phase | Temps par action |
|---|---|
| Début | 4 s |
| Puis | 3 s |
| Ensuite | 2 s |
| Fin | 1,5 s puis 1 s |

---

### Manche 3 – Le test technique

**Thème :** le test technique… mais sans une seule ligne de code.
**Objectif :** progresser le plus loin possible sur un parcours d'obstacles dans le temps imparti.
**Mécanique principale :** Obby (plateformes, sauts, obstacles).

> L'épreuve repose uniquement sur le déplacement et la coordination : **pas de quiz, pas d'énigme technique.**

**Obstacles thématiques**

| Obstacle | Traduction gameplay |
|---|---|
| **Code legacy** | Plateformes qui s'effondrent |
| **Bugs** | Obstacles mobiles ou imprévisibles |
| **Deadlines** | Passages nécessitant des sauts rapides et précis |
| **Production** | Dernière portion du parcours, particulièrement difficile |

**Classement**
- Basé sur la **progression** atteinte sur le parcours.
- Bonus éventuel pour les joueurs qui **atteignent l'arrivée**.
- À la fin du temps imparti, les candidats les moins avancés sont éliminés.

---

### Manche 4 – L'entretien avec le boss

**Thème :** l'entretien final, où tous les coups sont permis.
**Objectif :** être le dernier candidat encore en jeu.
**Mécanique principale :** sumo / arène en auto-tamponneuses.

**Déroulement**
1. Les candidats restants sont transformés en **auto-tamponneuses**.
2. Ils sont placés sur une **plateforme circulaire suspendue au-dessus d'un bassin de lave**.
3. Ils peuvent se déplacer et déclencher un **dash** (avec temps de recharge) pour percuter leurs adversaires et les éjecter ; un dash raté peut emporter son auteur dans le vide (voir `3C.md`).
4. Tout joueur qui tombe dans la lave est éliminé.
5. Le dernier candidat encore sur la plateforme remporte la partie.

---

## 5. Condition de victoire

Un seul joueur peut gagner une partie.
Il doit survivre aux trois premières étapes du recrutement, puis remporter l'affrontement final contre les autres candidats.

**Le dernier candidat debout décroche le poste !**

---

## 6. Direction artistique et ton

- **Ton :** humoristique et satirique, caricature des situations absurdes du recrutement.
- **Univers :** coloré, exagéré, immédiatement lisible.
- **Accessibilité :** règles simples et mécaniques faciles à prendre en main, pour tous les profils de joueurs.

---

## 7. Points à préciser

Éléments non encore définis dans le concept, à trancher avant ou pendant la production :

- **Nombre d'éliminés par manche.** Exemple de progression possible : 16 → 12 → 8 → 4 → 1.
- **Durée de chaque manche** et durée totale cible d'une partie.
- **Valeurs exactes** des boutons de la manche 1 (prioritaire, fausse candidature) et fréquence d'apparition.
- **Détection des actions** en manche 2 (comment le serveur valide qu'une action a été correctement reproduite).
- **Mesure de la progression** en manche 3 (checkpoints, distance, etc.) et montant du bonus d'arrivée.
- **Gestion des égalités** au moment des éliminations.
- **Contrôles des auto-tamponneuses** en manche 4 (accélération, boost, cooldown) et éventuel rétrécissement de la plateforme pour éviter les parties trop longues.
- **Expérience des joueurs éliminés** : mode spectateur, retour au lobby, etc.
- **Lobby / matchmaking** : que se passe-t-il s'il y a moins de 16 joueurs ?
