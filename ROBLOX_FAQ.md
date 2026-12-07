# Roblox — Questions / Réponses

Journal des questions posées pendant le développement de **THE LAST CANDIDATE**
(premier jeu Roblox). Voir aussi `ROBLOX_LINUX.md` pour l'installation de Studio.

---

## 1. Les jeux Roblox sont-ils stockés sur l'ordinateur ou dans le cloud ?

**Les deux, mais la référence c'est le cloud.**

### Dans le cloud (par défaut)
- Un jeu créé dans Roblox Studio est une **« place »** (un niveau) rattachée à
  une **« experience »** (le jeu), stockée sur les serveurs Roblox, liée à ton compte.
- *File → Save to Roblox* (ou *Publish to Roblox*) envoie la version sur le cloud.
- Roblox garde un **historique des versions** : on peut revenir à une ancienne
  version depuis le Creator Dashboard (create.roblox.com) ou dans Studio
  (*Game Settings* / *Version History*).
- Les joueurs jouent toujours à la version **publiée** sur le cloud.
- **Team Create** (travail à plusieurs en même temps) fonctionne uniquement en cloud.

### Sur l'ordinateur (optionnel)
- *File → Save to File* crée un fichier local :
  - `.rbxl` → format binaire (compact)
  - `.rbxlx` → format XML (lisible, plus gros)
- Utile comme **sauvegarde perso** ou pour travailler hors ligne.
- Studio fait aussi des **auto-sauvegardes** locales en cas de plantage.

### Sauvegarder ≠ Publier
| Action                  | Effet                                                   |
|-------------------------|---------------------------------------------------------|
| Save to Roblox          | Enregistre sur le cloud, **pas visible** des joueurs    |
| Publish to Roblox       | Enregistre **et** met à jour la version jouée en ligne  |
| Save to File            | Copie locale uniquement                                 |

### Pour la suite : Rojo (code sur le disque)
Par défaut, les scripts Lua vivent **dans** la place (donc dans le cloud).
L'outil **Rojo** permet de garder les scripts comme de vrais fichiers `.luau`
dans ce dossier, synchronisés en direct avec Studio. Avantages :
- Claude peut lire et modifier le code directement.
- On peut versionner avec git.

→ À envisager quand on commencera à coder les manches.

**Conseil** : publier régulièrement, et faire un *Save to File* avant chaque
gros changement.

---

## 2. Est-ce qu'un jeu Roblox peut se mettre sur Git ?

**Oui pour le code, plus difficilement pour le décor (la map).**

### Le problème
Git est fait pour des **fichiers texte** : il montre ligne par ligne ce qui a
changé. Un jeu Roblox est par défaut **un seul gros fichier** :
- `.rbxl` (binaire) → Git peut le stocker, mais ne peut pas montrer les
  différences ni fusionner deux versions. Peu utile.
- `.rbxlx` (XML) → c'est du texte, mais très verbeux : déplacer un seul bloc
  modifie des dizaines de lignes illisibles. Mieux que rien, sans plus.

### La bonne méthode : Rojo
**Rojo** découpe le jeu en vrais fichiers dans le dossier du projet :

```
last-candidate/
├── default.project.json     ← décrit où chaque fichier va dans le jeu
├── src/
│   ├── server/              ← scripts serveur (.server.luau)
│   ├── client/              ← scripts joueur  (.client.luau)
│   └── shared/              ← modules communs (.luau)
└── .gitignore
```

- Chaque script est un fichier `.luau` → Git suit chaque modification
  proprement, et Claude peut les lire/modifier.
- Rojo synchronise en direct ces fichiers avec Studio (plugin Rojo dans Studio).

### Et le décor (map, modèles 3D, UI construite à la main) ?
Ce qu'on construit à la souris dans Studio se gère mal en texte. Deux options :
1. **Le laisser dans le cloud** (la place sauvegardée sur Roblox) → le plus
   simple, c'est ce que font la plupart des équipes : *code dans Git, décor
   dans le cloud*.
2. Exporter des morceaux en modèles `.rbxm` / `.rbxmx` et les mettre dans Git
   comme sauvegarde.

### Fichiers à ne pas mettre dans Git (`.gitignore`)
```
*.rbxl.lock
*.rbxlx.lock
sourcemap.json
```

### Hébergement
GitHub / GitLab fonctionnent normalement. Penser à mettre le dépôt en
**privé** si on ne veut pas que le code soit visible.

**Résumé** : Git + Rojo pour tout le code, cloud Roblox pour la map.

---

## 3. Je peux garder le jeu sur Roblox et le code sur Git ?

**Oui, c'est exactement l'organisation recommandée.**

| Quoi                                  | Où ça vit           | Outil         |
|---------------------------------------|---------------------|---------------|
| Map, décor, modèles 3D, lumières      | Cloud Roblox        | Roblox Studio |
| Scripts (logique des manches, etc.)   | Fichiers + Git      | Rojo          |

### Comment ça marche au quotidien
1. Ouvrir la place dans Studio (depuis le cloud).
2. Lancer `rojo serve` dans le dossier du projet, puis cliquer **Connect** dans
   le plugin Rojo de Studio.
3. Les scripts des fichiers `.luau` apparaissent dans Studio et se mettent à
   jour à chaque modification.
4. On teste dans Studio (*Play* / *Clients and Servers*).
5. Code OK → `git commit` (sauvegarde du code).
6. Jeu OK → *Publish to Roblox* (la map **et** une copie des scripts partent en
   ligne pour les joueurs).

### ⚠️ Règle d'or : on ne modifie jamais un script directement dans Studio
La **source de vérité du code, ce sont les fichiers**. Rojo envoie les
fichiers → vers Studio, pas l'inverse. Un script modifié dans Studio sera
**écrasé** à la prochaine synchro. Toujours modifier le fichier `.luau`.

À l'inverse, la map se modifie **uniquement dans Studio** (Rojo n'y touche pas,
tant qu'on ne lui dit pas de gérer ces dossiers).

### Bon à savoir
- La copie publiée sur Roblox contient aussi le code (les joueurs en ont besoin
  pour jouer). Git sert d'**historique** et de **sauvegarde** du code, pas de
  remplacement du cloud.
- Si la map est perdue/cassée → historique des versions Roblox.
  Si le code est cassé → historique Git.
