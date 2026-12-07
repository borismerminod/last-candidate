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
- **Texte trop petit (écran 4K/5K)** : l'interface Qt de Studio ignore le DPI
  de Wine, il faut forcer l'échelle Qt (déjà appliqué sur ce PC, avec le DPI Wine à 192) :

  ```bash
  # Rendre permanent (2 = 200 %, 1.5 = 150 %)
  flatpak override --user --env=QT_SCALE_FACTOR=2 org.vinegarhq.Vinegar

  # Annuler
  flatpak override --user --unset-env=QT_SCALE_FACTOR org.vinegarhq.Vinegar
  ```

  Complément : DPI de Wine (192 = 200 %, 144 = 150 %, 96 = 100 % d'origine), Studio fermé :

  ```bash
  flatpak run --command=sh org.vinegarhq.Vinegar -c 'WINEPREFIX="$HOME/.var/app/org.vinegarhq.Vinegar/data/vinegar/prefixes/studio" "$HOME"/.var/app/org.vinegarhq.Vinegar/data/vinegar/kombucha-*/bin/wine reg add "HKCU\\Control Panel\\Desktop" /v LogPixels /t REG_DWORD /d 192 /f'
  ```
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
