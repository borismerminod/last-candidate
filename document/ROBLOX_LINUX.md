# Roblox sur Linux — Aide-mémoire

Roblox n'est pas officiellement supporté sur Linux. On passe par des outils communautaires distribués via Flatpak :

| Outil   | Rôle                                   | ID Flatpak              |
|---------|----------------------------------------|-------------------------|
| Vinegar | Roblox **Studio** (via Wine)           | `org.vinegarhq.Vinegar` |
| Sober   | Roblox **joueur** (client Android)     | `org.vinegarhq.Sober`   |

---

## 1. Installation (une seule fois)

```bash
# Flatpak
sudo apt install flatpak

# Dépôt Flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# Roblox Studio (Vinegar)
flatpak install flathub org.vinegarhq.Vinegar

# (Optionnel) Roblox joueur (Sober)
flatpak install flathub org.vinegarhq.Sober
```

> Après la première installation de Flatpak, fermer puis rouvrir la session
> pour que les applis apparaissent dans le menu.

---

## 2. Lancer

```bash
# Roblox Studio (Studio se télécharge au premier lancement)
flatpak run org.vinegarhq.Vinegar

# Fenêtre de configuration de Vinegar
flatpak run --command=vinegar org.vinegarhq.Vinegar manage

# Roblox joueur (pour tester le jeu publié comme un vrai joueur)
flatpak run org.vinegarhq.Sober
```

Les logs s'affichent dans le terminal : utile pour diagnostiquer un plantage.

---

## 3. Mettre à jour

```bash
# Tout mettre à jour (Vinegar, Sober, runtimes)
flatpak update

# Seulement Vinegar
flatpak update org.vinegarhq.Vinegar
```

---

## 4. Dépannage

```bash
# Forcer la fermeture si Studio est bloqué
flatpak kill org.vinegarhq.Vinegar

# Vérifier ce qui est installé
flatpak list --app | grep -i vinegarhq
```

- **Studio rame** : dans la config Vinegar, *Graphics Mode* = DXVK, et
  *Graphics Card* = carte dédiée sur un portable à double GPU.
- **Interface trop petite ou trop grande (taille du texte, des panneaux)**
  Deux réglages agissent ensemble, à adapter à l'écran :

  | Écran                     | `QT_SCALE_FACTOR` | DPI de Wine |
  |---------------------------|-------------------|-------------|
  | Full HD (1920×1080)       | aucun (retiré)    | 96 (100 %)  |
  | 2K / 1440p                | 1.25 ou 1.5       | 120 ou 144  |
  | 4K / 5K                   | 2                 | 192 (200 %) |

  1. **Échelle Qt** : l'interface Qt de Studio (panneaux, menus) ignore le
     DPI de Wine, elle se règle par une variable d'environnement :

     ```bash
     # Forcer une échelle (2 = 200 %, 1.5 = 150 %)
     flatpak override --user --env=QT_SCALE_FACTOR=2 org.vinegarhq.Vinegar

     # Revenir à 100 % (écran Full HD)
     flatpak override --user --unset-env=QT_SCALE_FACTOR org.vinegarhq.Vinegar
     ```

  2. **DPI de Wine** (192 = 200 %, 144 = 150 %, 120 = 125 %, 96 = 100 %
     d'origine), Studio fermé ; remplacer `96` par la valeur voulue :

     ```bash
     flatpak run --command=sh org.vinegarhq.Vinegar -c 'WINEPREFIX="$HOME/.var/app/org.vinegarhq.Vinegar/data/vinegar/prefixes/studio" "$HOME"/.var/app/org.vinegarhq.Vinegar/data/vinegar/kombucha-*/bin/wine reg add "HKCU\\Control Panel\\Desktop" /v LogPixels /t REG_DWORD /d 96 /f'
     ```

  Vérifier les réglages en place :
  `cat ~/.local/share/flatpak/overrides/org.vinegarhq.Vinegar` (ligne
  `QT_SCALE_FACTOR`) et
  `grep LogPixels ~/.var/app/org.vinegarhq.Vinegar/data/vinegar/prefixes/studio/user.reg`
  (`c0` = 192, `60` = 96). Fermer **complètement** Studio
  (`flatpak kill org.vinegarhq.Vinegar`) puis le relancer pour voir l'effet.

  > Historique : réglé d'abord pour un écran 4K (200 % + 192), ce qui rend
  > tout deux fois trop grand sur les écrans Full HD actuels (1920×1080 et
  > 1280×1024) → repasser à 100 % (sans `QT_SCALE_FACTOR`, DPI 96).

- **Le dossier du projet n'apparaît pas dans *Save to File* / *Open***
  Ce n'est **pas** un problème de `chmod`. Vinegar tourne dans le **bac à sable
  Flatpak**, qui ne voit que `~/Documents` et `~/Images`, pas le reste du home.
  On lui donne accès au seul dossier du projet (Studio fermé) :

  ```bash
  flatpak override --user --filesystem=~/last-candidate org.vinegarhq.Vinegar
  ```

  Dans la fenêtre d'enregistrement de Studio (fenêtre Wine), le dossier se
  trouve ensuite dans le lecteur **Z:** → `Z:\home\<utilisateur>\last-candidate`.
  Vérifier les accès : `flatpak info --show-permissions org.vinegarhq.Vinegar`
  (ligne `filesystems=`). Annuler :
  `flatpak override --user --nofilesystem=~/last-candidate org.vinegarhq.Vinegar`
- **Caméra de Studio qui tourne beaucoup trop vite (clic droit)**
  Problème connu de Studio sous Wine **avec Wayland** (c'est le cas sur ce PC :
  Ubuntu GNOME en Wayland). Dans l'ordre, du plus simple au plus radical :
  1. Dans Studio, **File → Studio Settings**, taper `camera` dans la barre de
     recherche :
     - *Camera Orbit Sensitivity* (si présent dans la version) → baisser. C'est
       le réglage qui vise la rotation.
     - *Shift Key Multiplier* → remettre à 1 ou moins (une valeur haute
       accélère aussi la rotation).
     - *Camera Speed* → 1 ou moins (ralentit aussi les déplacements).
  2. Pendant un test (*Play*), baisser la sensibilité dans le menu Roblox
     (Échap → Paramètres) : d'après le forum, elle s'appliquerait aussi à la
     caméra de Studio (non confirmé).
  3. Le **DPI de Wine** joue sur la vitesse de rotation (voir « Interface
     trop petite ou trop grande » ci-dessus). Le changer modifie aussi la
     taille du texte.
  4. Session **X11** au lieu de Wayland (règle le problème d'après le forum).
     Sur les Ubuntu récents, la session « Ubuntu sur Xorg » n'est plus proposée
     à la connexion : solution de dernier recours.
  5. Baisser la sensibilité de la souris dans les réglages d'Ubuntu (agit sur
     tout le bureau).
- **Studio ne démarre plus après une mise à jour Roblox** : forcer une version
  de Studio dans la config Vinegar (voir le guide DevForum ci-dessous).
- **Données Vinegar** (Wine, Studio, config) :
  `~/.var/app/org.vinegarhq.Vinegar/`

### Réinitialisation complète (dernier recours)

⚠️ Supprime aussi la config et le Studio téléchargé (tes jeux restent sur ton
compte Roblox, pas en local, sauf les fichiers `.rbxl` que tu aurais
enregistrés dans ce dossier).

```bash
flatpak uninstall --delete-data org.vinegarhq.Vinegar
flatpak install flathub org.vinegarhq.Vinegar
```

---

## 5. Tester le jeu dans Studio

- **Play** : test solo rapide.
- **Test → Clients and Servers** : serveur local + 2 à 4 joueurs simulés.
  Indispensable pour tester un battle royale (éliminations, manches).

---

## Liens

- Guide DevForum (tenu à jour) : https://devforum.roblox.com/t/nov-2026-the-ultimate-guide-on-how-to-run-roblox-on-linux-studio-player/3171920
- Vinegar (GitHub) : https://github.com/vinegarhq/vinegar
- Vinegar (Flathub) : https://flathub.org/apps/org.vinegarhq.Vinegar
