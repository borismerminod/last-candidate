# ComfyUI — Guide du projet

Notes sur ComfyUI (génération d'images, de modèles 3D et de sons par IA, en
local) pour créer des ressources de **THE LAST CANDIDATE**. Rangées par thème.
Ce qui concerne l'import dans Roblox (limites, `MeshPart`, modération) est dans
`ROBLOX_FAQ.md`, partie 14.

---

## L'essentiel en 1 minute

| Quoi | Où / comment |
|---|---|
| Installation | `~/ComfyUI`, environnement Python 3.12 dans `~/ComfyUI/.venv` |
| Lancer | `cd ~/ComfyUI && source .venv/bin/activate`, puis la commande de lancement (partie 2) |
| Interface | http://127.0.0.1:8188 dans le navigateur |
| Modèles | `~/ComfyUI/models/<type>/` (partie 3) |
| Images produites | `~/ComfyUI/output/` |
| Limite de la machine | **8 Go de mémoire vidéo** (AMD RX 6600) : c'est elle qui décide quels modèles tournent |

ComfyUI est un éditeur **à nœuds** : on relie des boîtes (charger un modèle,
écrire un prompt, échantillonner, enregistrer). Équivalent Unity : le *Shader
Graph*, appliqué à la génération d'images. Un assemblage de nœuds s'appelle un
**workflow**.

---

## 1. La machine

- Carte graphique : **AMD Radeon RX 6600**, 8 Go de VRAM, puce `gfx1032`.
- RAM : 30 Go (+ 8 Go de swap). Processeur : sert de repli, très lent pour l'image.
- Liaison carte ↔ carte mère : **PCIe 3.0 × 8** (la carte ne câble que 8
  lignes, et l'emplacement de la carte mère est en PCIe 3.0), soit environ
  **7 Go/s** au mieux. C'est la vitesse à laquelle la RAM peut alimenter la
  carte graphique.
- Pas de NVIDIA, donc pas de CUDA : PyTorch s'installe en version **ROCm**
  (l'équivalent AMD de CUDA).
- Le RX 6600 n'est pas officiellement pris en charge par ROCm. On la fait
  passer pour une carte proche avec `HSA_OVERRIDE_GFX_VERSION=10.3.0`.

### Pourquoi un LLM de 35B tourne, mais pas un gros modèle d'image
Qwen4‑35B‑A3B (LM Studio) n'active que **3 milliards** de paramètres par mot :
il peut rester en RAM et calculer sur le processeur, c'est lent mais
supportable. Un modèle d'image refait des calculs sur **tout** le modèle, à
chaque étape : ce qui ne tient pas dans la carte graphique doit lui être
renvoyé depuis la RAM **à chaque étape** (voir ci-dessous). Les modèles de LM
Studio (`.gguf` de texte) ne servent pas à générer des images.

### Répartir un modèle entre la carte graphique et la RAM
**C'est déjà ce que fait `--lowvram`** : le modèle est gardé en RAM (le
processus `python main.py` en occupe plus de 13 Go), et ComfyUI envoie à la
carte, morceau par morceau, la partie en cours de calcul.

Le prix : à chaque étape, la partie qui ne tient pas dans la carte traverse la
liaison PCIe (≈ 7 Go/s ici). Estimation grossière : chaque Go en trop coûte
environ 0,15 à 0,3 s **par étape**. Pour un modèle qui dépasse de 5 Go, sur 25
étapes, compter de 20 s à 40 s de plus. Faisable jusqu'à ~12–15 Go, très lent
au-delà.

Trois façons de réduire ce qui doit passer :
1. **Laisser le lecteur de prompt en RAM.** Dans les modèles récents, le
   *text encoder* est souvent la plus grosse partie (plusieurs Go), mais il
   ne sert **qu'une fois par image**, pas à chaque étape. S'il est chargé par un
   nœud séparé (**Load CLIP**, **DualCLIPLoader**…) qui propose un réglage
   `device`, le mettre sur `cpu`.
2. **Prendre une version compressée en GGUF**, le même principe que dans LM
   Studio : un modèle Q5 ou Q8 pèse 2 à 3 fois moins pour une perte de qualité
   faible. Il faut l'extension **ComfyUI‑GGUF** (installation : partie 2,
   *Installer une extension*), qui ajoute le nœud **Unet Loader (GGUF)** ; les fichiers vont dans
   `models/unet/` ou `models/diffusion_models/`. Chercher « *nom du modèle*
   GGUF » sur Hugging Face.
3. **Garder de la place pour le bureau** : `--reserve-vram 1` laisse 1 Go de
   la carte à l'affichage, ce qui limite les plantages de la session.

| Option de lancement | Effet |
|---|---|
| `--lowvram` | Le modèle vit en RAM, la carte reçoit ce qu'elle calcule (utilisé ici) |
| `--novram` | Encore plus économe, encore plus lent : dernier recours |
| `--reserve-vram 1` | Réserve 1 Go de la carte pour le reste du système |

**Limite en RAM** : 30 Go au total, dont ComfyUI prend déjà une bonne part.
Ne pas lancer LM Studio en même temps. Si la RAM se remplit, Linux utilise
le swap (sur disque) et tout devient extrêmement lent.

---

## 2. Installation (déjà faite, pour référence)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh          # gestionnaire Python
git clone https://github.com/comfyanonymous/ComfyUI ~/ComfyUI
cd ~/ComfyUI && uv venv --python 3.12 && source .venv/bin/activate
uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/rocm6.4
uv pip install -r requirements.txt
```

- **Python 3.12** et pas celui du système (3.14, trop récent pour PyTorch ROCm).
  Comme épingler une version de l'éditeur Unity pour un projet.
- L'adresse ROCm (`rocm6.4`) change avec les versions : vérifier dans le README
  de ComfyUI, partie *AMD GPUs (Linux)*.
- Installé : PyTorch 2.9.1 + ROCm 6.4.

### Commande de lancement (celle qui marche)
```bash
HSA_OVERRIDE_GFX_VERSION=10.3.0 python main.py --lowvram --use-split-cross-attention --reserve-vram 1 --enable-manager
```
| Option | Rôle |
|---|---|
| `HSA_OVERRIDE_GFX_VERSION=10.3.0` | Fait accepter le RX 6600 par ROCm |
| `--lowvram` | Ne garde sur la carte que la partie du modèle en cours de calcul |
| `--use-split-cross-attention` | Découpe le calcul le plus lourd : tâches plus courtes, le bureau ne se bloque pas |
| `--reserve-vram 1` | Laisse 1 Go de la carte à l'affichage du bureau |
| `--enable-manager` | Active ComfyUI‑Manager (à installer d'abord, voir ci-dessous) |
| `--cpu-vae` (si besoin) | Fait l'étape **VAE Decode** sur le processeur, si le plantage arrive à 100 % |

### Installer ComfyUI‑Manager (extensions et modèles)
Le Manager n'est **pas installé d'office** : il est livré à part, sous forme
de paquet Python (`comfyui_manager`, listé dans `manager_requirements.txt`).
Équivalent Unity : le *Package Manager*, mais à activer soi-même.
```bash
cd ~/ComfyUI && source .venv/bin/activate && uv pip install -r manager_requirements.txt
```
Puis relancer ComfyUI **avec `--enable-manager`** : un bouton **Manager**
apparaît dans la barre du haut. Sans cette option, il reste invisible même
installé.

### Installer une extension (*custom node*)
**Manager → Custom Nodes Manager** → rechercher → **Install** → redémarrer
ComfyUI (bouton **Restart**, puis recharger la page).

⚠️ Une extension est du **code Python qui s'exécute sur le PC** sans
contrôle. N'installer que des extensions connues (beaucoup d'étoiles sur
GitHub, auteur identifié).

**Sans le Manager** (plan B), à la main, ComfyUI arrêté :
```bash
cd ~/ComfyUI/custom_nodes && git clone <adresse GitHub de l'extension>
cd <dossier> && uv pip install -r requirements.txt
```
Exemple : **ComfyUI‑GGUF**, de l'auteur *city96*
(`https://github.com/city96/ComfyUI-GGUF`).

### Mettre à jour
```bash
cd ~/ComfyUI && git pull && source .venv/bin/activate && uv pip install -r requirements.txt
```

---

## 3. Les modèles : où les ranger

| Dossier de `~/ComfyUI/models/` | Contenu | Exemples installés |
|---|---|---|
| `checkpoints/` | Modèles complets (image, 3D) | `sd_xl_base_1.0.safetensors`, `hunyuan3d-dit-v2_fp16.safetensors` |
| `diffusion_models/` | Modèles récents livrés en morceaux (la partie « dessin ») | |
| `text_encoders/` | La partie qui lit le prompt | |
| `vae/` | Passage de l'espace latent à l'image visible | |
| `clip_vision/` | Lecture d'une image en entrée | |
| `loras/` | Petits ajouts de style ou de personnage | |

Après avoir ajouté un fichier : touche **R** dans ComfyUI (ou recharger la
page), puis le choisir dans le nœud de chargement.

### Télécharger depuis l'application
- **Workflow → Browse Templates** : choisir un modèle de workflow. S'il manque
  des fichiers, une fenêtre **Missing models** propose un bouton **Download**.
- **Manager → Model Manager** (ComfyUI‑Manager) : catalogue de modèles. Le
  Manager doit être installé et activé d'abord (partie 2).

### ⚠️ Le piège : le fichier arrive dans Téléchargements
Le bouton **Download** passe par le navigateur, qui range le fichier dans
`~/Téléchargements` et non dans `~/ComfyUI/models/`. Le déplacer :
```bash
mv ~/Téléchargements/<fichier>.safetensors ~/ComfyUI/models/checkpoints/
```
Pour l'éviter : Firefox → **Paramètres → Général → Téléchargements** → cocher
**Toujours demander où enregistrer les fichiers**.

Un fichier `.part` à côté = téléchargement pas fini.

---

## 4. Quels modèles pour 8 Go (AMD)

Tailles = téléchargement complet indiqué dans *Browse Templates* (une partie
peut rester en RAM). Au-delà d'environ 12 Go, c'est risqué sur cette machine.

### Image 2D
| Modèle | Taille | Avis |
|---|---|---|
| **Anima** (*image_anima_base_v1*) | 5,8 Go | ✅ Illustration et anime, à essayer pour un style de jeu |
| **SDXL** (installé) | 7 Go | ✅ Polyvalent. Variantes communautaires sur Civitai |
| **Z‑Image‑Turbo en GGUF** | 4 à 7 Go | ✅ **Choix conseillé pour monter en qualité** (voir ci-dessous) |
| Z‑Image‑Turbo int8 | 12 Go | ⚠️ À la limite ; le format `int8` n'est pas garanti sur AMD |
| Flux 3 Klein, Qwen Image 2.1, Krea 2 | 19 à 41 Go | ❌ Trop lourds |

### Modèle GGUF conseillé : Z‑Image‑Turbo
Pourquoi lui :
- 6 milliards de paramètres, nettement meilleur que SDXL, en Q5 il tient dans
  la carte (≈ 4,5 Go) ;
- **turbo** : 8 à 9 étapes au lieu de 25, un vrai gain sur une carte lente ;
- son lecteur de prompt (Qwen3‑4B) comprend de longues phrases naturelles ;
- licence **Apache 2.0** : usage commercial autorisé (jeu Roblox).

Les trois fichiers (le modèle est livré en morceaux) :

| Morceau | Fichier | Dossier de `models/` |
|---|---|---|
| Le « dessin » | `z_image_turbo-Q5_K_M.gguf` (chercher « Z-Image-Turbo GGUF » sur Hugging Face, prendre un dépôt très téléchargé) | `unet/` |
| Le lecteur de prompt | `qwen_3_4b_fp8_mixed.safetensors` (dépôt *Comfy-Org/z_image_turbo*, dossier `split_files/text_encoders`) ; si erreur, `qwen_3_4b.safetensors` | `text_encoders/` |
| Le VAE | `ae.safetensors` (même dépôt, `split_files/vae`) | `vae/` |

Quelle compression : **Q5_K_M** pour commencer ; **Q4_K_M** si la carte
sature ; **Q8_0** (≈ 7 Go) seulement si Q5 passe large.

Le workflow : ouvrir **Workflow → Browse Templates**, catégorie **Image**,
« **Z-Image-Turbo: texte vers image** » (pas la version *Int8*),
**refuser** le téléchargement du gros fichier `z_image_turbo_bf16`, puis
remplacer le nœud **Load Diffusion Model** par **Unet Loader (GGUF)** et
rebrancher sa sortie `MODEL` sur le KSampler. Garder les réglages du modèle de
workflow (peu d'étapes, `cfg` proche de 1).

Ce modèle de workflow arrive **en un seul bloc**, « Text to Image
(Z-Image-Turbo) » : c'est un **sous-graphe** (partie 5). Le champ
`unet_name` y est grisé et ne propose que les `.safetensors`, car il renvoie
au **Load Diffusion Model** caché dedans. Il faut d'abord ouvrir ou déplier le
bloc pour atteindre ce nœud.

⚠️ Avec `cfg` = 1, le **prompt négatif n'a aucun effet** (le KSampler ne
compare plus les deux prompts). Tout se joue dans le prompt positif : décrire
ce qu'on veut plutôt que ce qu'on ne veut pas.

Pour un style **illustration / anime**, **Anima** reste une bonne option et
n'a pas besoin de GGUF.

### 3D
| Modèle | Taille | Avis |
|---|---|---|
| **Hunyuan3D 2.0** (installé) | 4,9 Go | ✅ Une image → maillage blanc |
| **Hunyuan3D 2.1** | 4,9 Go | ✅ **Le meilleur choix local** : même taille, mêmes nœuds, géométrie plus propre |
| Hunyuan3D Multiview | 4,9 Go | Plus fidèle, mais demande plusieurs vues cohérentes du même objet |
| **BiRefNet v2** (détourage) | 0,6 Go | Utile seulement si le fond n'est pas propre (partie 6) |
| Direct3D‑V3 (affinage d'un maillage) | 6,3 Go | ⚠️ Format `int8` (voir ci-dessous) |
| Pixal3D multivue (avec textures) | 9,3 Go | ⚠️ `int8`, demande 4 vues (face, dos, côtés) |
| Pixal3D / TRELLIS.2 (une image, textures PBR) | 15,4 Go | ❌ Trop lourd dans ComfyUI. **En GGUF avec trellis.cpp : possible** (partie 6) |

**Les modèles `int8` sur cette carte** (vérifié dans le code de
`comfy_kitchen`) : leurs calculs rapides passent par les « cœurs matriciels »
(*WMMA*) des cartes AMD RDNA3 et plus récentes. Le RX 6600 (RDNA2) n'en a pas :
au mieux, ComfyUI décompresse les poids et calcule normalement, donc plus lent
et plus gourmand. À tenter seulement après Hunyuan3D 2.1.

**Hunyuan3D 2.1** : *Browse Templates* → **3D et textures** → « Hunyuan3D 2.1 :
modèle 3D à partir d'une seule vue ». Fichier `hunyuan_3d_v2.1.safetensors`
dans `models/checkpoints/`. Le workflow est un sous-graphe (à déplier) ;
réglages du modèle : KSampler 30 steps, `cfg` 5, latent 4096. Mettre
`num_chunks` à 2000 dans **VAEDecodeHunyuan3D** (partie 6).

**En ligne, beaucoup mieux mais payant** : *Browse Templates* propose des
modèles « API » qui calculent sur des serveurs (Hy3D 3.6, Meshy 7.5, Seed3D
3.0), **avec textures**. Il faut un compte Comfy et des crédits payants, et
l'image est envoyée à un service externe. Le PC n'est plus une limite.

Sur AMD, la génération de **textures** 3D en local dépend souvent de matériel
plus récent : compter sur la forme seule, et colorer dans Roblox.

### Animation (vidéo à partir d'une image et d'un prompt)
Les gros modèles vidéo (Wan Animate, LTX : 25 à 47 Go) sont trop lourds. Le
plus léger, **Wan 2.2 5B**, passe en GGUF :
*Browse Templates* → **Vidéo** → « Wan 2.2 5B Génération Vidéo ».

| Morceau | Fichier | Dossier |
|---|---|---|
| Modèle | `Wan2.2-TI2V-5B-Q5_K_M.gguf` (dépôt *QuantStack/Wan2.2-TI2V-5B-GGUF* ; versions « Turbo » à moins d'étapes chez d'autres) | `unet/` |
| Lecteur de prompt | `umt5_xxl_fp8_e4m3fn_scaled.safetensors`, sur `cpu` | `text_encoders/` |
| VAE | `wan2.2_vae.safetensors` | `vae/` |

Même montage que Z‑Image‑Turbo : **Unet Loader (GGUF)** à la place de
**Load Diffusion Model**. Le prompt décrit le **mouvement**.

Réglages pour 8 Go : le modèle de workflow demande 1280 × 704 et 121 images
(5 s), beaucoup trop. Commencer en **640 × 352, 49 images** (≈ 2 s), avec
**VAE Decode (Tiled)** (le décodage vidéo est encore plus lourd que pour une
image). Compter plusieurs minutes par essai.

**Pour Roblox**, une vidéo ne sert pas telle quelle (`ROBLOX_FAQ.md`,
partie 14). Pont possible : générer la vidéo d'une personne qui fait le geste
(corps entier, fond simple), puis la convertir en animation R15 avec la
capture depuis une vidéo de l'Éditeur d'animation de Studio. Filmer sa
webcam est souvent plus simple et plus précis.

TRELLIS.2 / trellis.cpp (partie 6) : mis de côté pour l'instant (2026-12-29).

### Musique et effets sonores
| Modèle | Taille | Pour quoi |
|---|---|---|
| **Stable Audio** (*audio_stable_audio_example*) | 5,7 Go | ✅ Effets sonores, courts extraits |
| **ACE‑Step v1 instrumentals** | 7,7 Go | ✅ Musique sans paroles, boucles de jeu |
| ACE Music Flash | 6,9 Go | ✅ Chansons complètes (récent, à tester) |
| Stable Audio 3, ACE‑Step 1.5 XL | 15 à 20 Go | ⚠️ / ❌ Trop lourds |

### Licences
Le jeu peut rapporter des Robux : vérifier sur la page Hugging Face de chaque
modèle que sa licence autorise l'**usage commercial** de ce qu'il produit.

### Plus loin
La seule vraie amélioration serait une carte avec **16 Go de VRAM ou plus**,
idéalement NVIDIA (la plupart de ces outils visent d'abord CUDA).

---

## 5. Générer une image

### Les blocs qui regroupent des nœuds : les sous-graphes
Certains modèles de workflow arrivent sous forme d'**un seul nœud** (ex.
« Text to Image (Z-Image-Turbo) »), avec une icône en haut à droite. C'est un
**sous-graphe** (*subgraph*) : plusieurs nœuds emballés dans un seul.
Équivalent Unity : un **prefab** qui contient plusieurs objets.

- Les champs affichés sur le bloc (`width`, `steps`, `unet_name`…) sont des
  **raccourcis** vers des réglages de nœuds internes. Un champ grisé ne se
  modifie qu'à l'intérieur.
- **Entrer dedans** : cliquer sur l'icône en haut à droite du bloc. Revenir au
  niveau principal : le fil d'Ariane en haut de l'écran.
- **Le déplier pour de bon** : clic droit sur le bloc → **Unpack Subgraph**
  (Dégrouper le sous-graphe). Tous les nœuds apparaissent à plat. Plus clair
  pour apprendre et pour remplacer un nœud.
- L'inverse : sélectionner plusieurs nœuds, clic droit → **Convert to
  Subgraph**, pour ranger son propre workflow.

### Le nœud KSampler : les paramètres
Le **KSampler** est le cœur du workflow. Il part d'une image de **bruit**
aléatoire et la « nettoie » étape par étape pour qu'elle corresponde au prompt.

| Entrée / sortie | Rôle |
|---|---|
| `model` | Le modèle qui dessine (vient de **Load Checkpoint**) |
| `positive` / `negative` | Les deux prompts, déjà traduits en nombres par les nœuds de texte |
| `latent_image` | L'image de départ dans l'**espace latent** (une version compressée de l'image). Vient de **Empty Latent Image**, qui fixe aussi la taille |
| `LATENT` (sortie) | Le résultat, encore compressé : **VAE Decode** le transforme en image visible |

| Paramètre | Ce qu'il fait | Valeurs pour SDXL |
|---|---|---|
| `seed` (graine) | Le numéro du bruit de départ. Même graine + mêmes réglages = **même image**. Comme `Random.InitState()` dans Unity | n'importe quel nombre |
| `control_after_generate` (contrôle après génération) | Que faire de la graine après chaque lancement : `randomize` (nouvelle à chaque fois), `fixed` (garder), `increment` / `decrement` (+1 / −1) | `randomize` pour explorer, **`fixed` pour régler les autres paramètres** |
| `steps` | Nombre d'étapes de nettoyage. Plus = plus de détails, jusqu'à un plafond ; le temps augmente d'autant | 20 à 30 |
| `cfg` | Force avec laquelle l'image doit **obéir au prompt**. Trop bas : l'image s'éloigne du prompt. Trop haut : couleurs brûlées, contrastes durs | 5 à 8 (modèles « turbo » : 1 à 2) |
| `sampler_name` | La méthode de calcul de chaque étape. `euler` : simple et rapide. `dpmpp_2m` : bon compromis. Les noms en `_ancestral` / `_sde` rajoutent du hasard à chaque étape : plus de variété, résultat moins stable | `dpmpp_2m` |
| `scheduler` | Comment le bruit diminue d'une étape à l'autre. `karras` garde plus d'étapes pour les détails fins à la fin. `normal` : régulier | `karras` |
| `denoise` | Part de l'image refaite. `1.00` = tout part du bruit (texte → image). Moins de 1 = on garde une partie d'une image existante (image → image) : `0.3` retouche légère, `0.6` gros changements | `1.00` |

**Méthode pour régler** : trouver une image qui plaît en `randomize`, passer en
`fixed`, puis changer **un seul** paramètre à la fois pour voir son effet.

### Réglages de départ (SDXL, cette machine)
| Réglage | Valeur |
|---|---|
| Taille | 1024 × 1024 (carré) ou 832 × 1216 (portrait) : SDXL est entraîné autour d'un mégapixel |
| `steps` / `cfg` | 25 à 28 / 6,5 à 7 |
| `sampler` / `scheduler` | `dpmpp_2m` / `karras` |

### Écrire un prompt
- **Positif** : ce qu'on veut, du plus important au moins important (sujet,
  détails, décor, style, lumière).
- **Négatif** : ce qu'on ne veut pas (`blurry, bad hands, text, watermark…`).
- **Poids** : `(pointed ears:1.3)` renforce un élément. Ne pas dépasser 1,5.
- **Varier sans tout changer** : même prompt, autre `seed`.
- Les prompts s'écrivent **en anglais** pour SDXL.

### Exemple : Lysenne, gardienne des fleurs (personnage original)
```
portrait of an elven flower keeper, young woman, long pointed ears,
silver-blond hair in a loose crown braid woven with small white blossoms,
soft amber eyes, gentle smile, flowing teal and cream layered robe
with embroidered golden vines, moss-green hooded cloak,
holding a slender wooden staff topped with a glowing seed,
standing in an overgrown stone garden, sunbeams through leaves,
floating petals, fantasy illustration, soft painterly style,
detailed face, warm natural lighting, high quality, masterpiece
```
Négatif :
```
lowres, blurry, bad anatomy, bad hands, extra fingers, missing fingers,
deformed face, asymmetrical eyes, extra limbs, cropped, out of frame,
watermark, signature, text, logo, oversaturated, harsh shadows,
plastic skin, duplicate, multiple people
```

### Améliorer une image « moyenne »
Par ordre d'efficacité :

**1. Changer de checkpoint** (le plus gros gain). SDXL base est un modèle de
départ, générique. Les variantes entraînées par la communauté (Civitai,
Hugging Face) sont nettement meilleures dans leur style : réalisme,
illustration, anime… Même taille, même workflow, même dossier `checkpoints/`.
Lire la page du modèle : il indique souvent ses réglages conseillés (`cfg`,
`sampler`, `steps`) et sa licence. Pour l'illustration : essayer aussi
**Anima** (partie 4).

**2. Agrandir en deux passes** (*hires fix*). On génère en 1024, on agrandit,
puis un second KSampler repasse avec un `denoise` faible : il **ajoute des
détails** sans changer la composition.
```
VAE Decode → Upscale Image (using Model) → Upscale Image By (0.375)
          → VAE Encode → KSampler n°2 (denoise 0.35, steps 20) → VAE Decode → Save Image
```
- **Load Upscale Model** : un modèle d'agrandissement ×4 (RealESRGAN,
  UltraSharp…), quelques dizaines de Mo, dans `models/upscale_models/`. Modèle
  de workflow : *utility-gan_upscaler*.
- `0.375` × 4 = ×1,5 au final : 1024 → 1536. Plus grand est risqué avec 8 Go.
- Même `model`, mêmes prompts sur le second KSampler.
- `denoise` du second passage : 0,25 = détails seulement, 0,5 = l'image commence
  à changer.
- Avec 8 Go : remplacer **VAE Decode / VAE Encode** par leurs versions **(Tiled)**
  (par tuiles), sinon la carte peut saturer à 1536.
- Version la plus légère : l'agrandissement seul (sans second KSampler). Plus
  net, mais n'ajoute pas de vrais détails.

**3. Ajuster les réglages.** Pour SDXL, `cfg` 5 à 6 donne souvent des images
plus naturelles que 7. Essayer `dpmpp_2m_sde` + `karras`, 30 steps. Graine
fixée pour comparer (méthode plus haut).

**4. Mieux décrire.** SDXL comprend les phrases : décrire la **lumière**
(`golden hour, rim light`), le **cadrage** (`close-up, 85mm lens, shallow depth
of field`) et la **technique** (`digital painting, detailed brushwork`) aide
plus que d'empiler `masterpiece, best quality`.

**5. Réparer les visages et les mains.** Le nœud **FaceDetailer** (extension
*Impact Pack*, via **Manager → Custom Nodes**) détecte le visage, le
régénère en plus grand puis le recolle. Utile quand le personnage est petit
dans l'image.

### Personnages existants
Ne pas reproduire un personnage protégé (jeu vidéo, film…) : il ne pourrait pas
aller dans un jeu Roblox publié. Créer un personnage original, avec son propre
nom, ses couleurs et sa tenue.

---

## 6. Image → modèle 3D

### La chaîne
1. **Image** pensée pour la 3D (ci-dessous), avec Z‑Image‑Turbo ou SDXL, en
   1024 × 1024, fond **blanc uni**. Elle arrive dans `~/ComfyUI/output/`.
2. **Hunyuan3D** : *Browse Templates*, catégorie **3D et textures**,
   « **Hunyuan3D 2.0** » (installé) ou « Hunyuan3D 2.1 : modèle 3D à partir
   d'une seule vue ». Charger l'image dans le nœud **Load Image** (bouton
   d'envoi, ou glisser le fichier dessus). Résultat : un `.glb` dans
   `~/ComfyUI/output/3d/`, visible dans le nœud d'aperçu 3D.
3. **Blender** puis **Studio** : voir `ROBLOX_FAQ.md`, partie 14.

**Le détourage** (« Suppression de l'arrière-plan: BiRefNet v2 », catégorie
**Outils image**, modèle dans `models/background_removal/`) ne sert que si le
fond n'est **pas** propre. Attention : il ajoute de la transparence, mais
le workflow Hunyuan3D lit seulement les couleurs (le fond d'origine reste
visible pour lui). Il faut alors recoller l'objet détouré sur un fond blanc
avant la 3D. Avec un fond blanc uni dès la génération, on s'en passe.

### Une image qui passe bien en 3D
Le modèle reconstruit le volume à partir de la **silhouette** : il ne
« comprend » pas l'objet.

| À faire | À éviter |
|---|---|
| Objet ou personnage **entier**, centré, avec de la marge | Gros plan, objet coupé |
| Fond **blanc uni** (ou détouré) | Décor, feuillage, flou d'arrière-plan |
| Vue de trois quarts, lumière de studio | Lumière très douce sans ombres |
| Formes simples, épaisses | Cheveux longs, tissus flottants, particules |
| Personnage en **A‑pose**, bras décollés du corps | Pose dynamique, bras croisés |
| Format **carré** 1024 × 1024 | Portrait allongé |

Exemple pour un personnage (« figurine ») :
```
full body character, elven flower keeper, standing in A-pose, arms slightly away from body,
front three-quarter view, centered, entire figure visible with margin around,
short silver-blond hair tied in a braid, pointed ears, small crown of white flowers,
teal and cream robe, moss-green short cape, simple wooden staff held vertically,
stylized 3D game character, chunky proportions, clean shapes, smooth surfaces,
plain white background, flat studio lighting, soft ground shadow, figurine, toy render
```
Négatif :
```
close-up, portrait, cropped, out of frame, cut off feet, background scenery, foliage,
bokeh, particles, floating petals, long flowing hair, flowing cloth, wind,
multiple characters, dynamic pose, crossed arms, realistic skin, painterly,
text, watermark, blurry, lowres
```

Commencer par un **objet simple** (une chaise) : les personnages (visage,
mains, cheveux) sont le cas le plus difficile.

### Réglages du décodage 3D
Dans le nœud **VAEDecodeHunyuan3D** (réglages « avancés », parfois masqués ;
le modèle de workflow est un sous-graphe à déplier, partie 5) :
- `num_chunks` : **nombre de points calculés à la fois** (vérifié dans le code
  de ComfyUI), 8000 par défaut. Le **baisser** (2000) rend chaque calcul plus
  court : moins de risque de bloquer la carte, un peu plus lent.
- `octree_resolution` : finesse de la grille du maillage, 256 par défaut.
  La baisser (192) si ça plante encore ; la monter pour plus de détails.

C'est l'étape la plus risquée sur cette machine, comme le **VAE Decode** des
images. Autres réglages du modèle de workflow (à garder) : KSampler 20 steps,
`cfg` 8, `euler` / `normal` ; **VoxelToMesh** `surface net`, seuil 0,6.

### Plus fidèle : TRELLIS.2 en GGUF avec trellis.cpp (hors ComfyUI)
**Le constat** (vérifié le 2026-12-29) :
- Des versions **GGUF** de TRELLIS.2 et Pixal3D existent sur Hugging Face
  (Q4 ≈ 0,8 Go, Q8 ≈ 1,4 Go par morceau).
- L'extension ComfyUI qui les charge (*ComfyUI‑Trellis2‑GGUF*) dépend de
  modules compilés **pour NVIDIA uniquement** (`cumesh`, `nvdiffrast`,
  `flex_gemm`, `o_voxel`) et n'est testée que sous Windows : **inutilisable
  ici**.
- **trellis.cpp** (GitHub *pwilkin/trellis.cpp*, licence MIT) est un programme
  indépendant, en C++, qui fait tout TRELLIS.2 à partir des GGUF : détourage,
  modèle 3D, **textures**, export `.glb`. Il tourne en **Vulkan**, qui
  fonctionne sur le RX 6600 sans ROCm (pilote RADV, vérifié avec `vulkaninfo`).
  Il sait aussi faire Pixal3D et Direct3D‑V3.

**Installer Trellis Studio** (application de bureau : glisser une image,
cliquer, faire tourner le modèle). Lire le script avant de le lancer :
```bash
curl -fsSL https://raw.githubusercontent.com/pwilkin/trellis.cpp/main/install/install.sh | less
```
```bash
curl -fsSL https://raw.githubusercontent.com/pwilkin/trellis.cpp/main/install/install.sh | bash -s -- --backend vulkan --quant q8
```
- `--backend vulkan` : le bon choix pour cette carte AMD (le ROCm de trellis.cpp
  demande un autre ROCm, en version 7).
- `--quant q8` : poids GGUF Q8, ≈ 9,5 Go, quasi sans perte. `q4` ≈ 6 Go, un peu
  moins bon. Sans l'option : f16, 16,5 Go.
- Installé dans `~/.local/share/trellis-studio/` (programme, poids, journaux
  dans `logs/`) et `~/.config/trellis-studio/config.json`.

**Réglages pour 8 Go** :
| Réglage | Valeur | Pourquoi |
|---|---|---|
| Résolution | **512** (« light ») | Le mode 1024 (« cascade ») est prévu pour une carte de 16 Go |
| Texture | au choix | Textures PBR sur un atlas UV ; Roblox accepte une texture jusqu'à 1024 × 1024 |
| Nombre de faces (`--faces` en ligne de commande) | ≈ 10 000 | Roblox : 20 000 triangles maximum par maillage. Sinon, réduire dans Blender |
| Détourage | auto | Il détoure lui-même (BiRefNet) |

**Précautions** : fermer ComfyUI et LM Studio avant (mémoire vidéo et RAM).
La carte peut aussi se bloquer pendant un long calcul : enregistrer son
travail avant un essai.

**Licence** : les poids TRELLIS.2 sont sous licence MIT ; le dépôt GGUF indique
que la licence de DINOv3 (le lecteur d'image) autorise aussi l'usage
commercial des modèles produits.

### Le résultat est une statue
Le maillage n'a **pas de squelette** : il ne peut pas être animé sans être
riggé dans Blender.

### Ce que sort Hunyuan3D (mesuré sur les premiers essais)
| Fichier | Triangles | Texture |
|---|---|---|
| `output/3d/ComfyUI_00001_.glb` | ≈ 432 000 | aucune |
| `output/3d/ComfyUI_00002_.glb` | ≈ 395 000 | aucune |
| `output/3d/ComfyUI_00003_.glb` | ≈ 636 000 | aucune |

Soit **20 à 30 fois** la limite de Roblox (20 000), et une taille arbitraire
(≈ 2 unités). C'est une **première version** : il faut toujours la reprendre
dans Blender (voir `ROBLOX_FAQ.md`, partie 14).

### Reprendre le modèle dans Blender avec l'aide de Claude
Blender se pilote en Python, y compris **sans fenêtre** :
`blender -b -P script.py`. Claude peut écrire et lancer un tel script qui :
importe le `.glb`, fusionne les sommets en double, **réduit les triangles**,
recalcule les normales, pose l'objet au sol, le met à l'échelle en studs et
exporte un `.fbx` prêt pour Studio, plus une image d'aperçu pour vérifier.
On ouvre ensuite le résultat dans Blender pour les retouches à la main.

Ce que Blender peut améliorer : nombre de triangles, trous, objet symétrique
(garder une moitié et la refléter avec le modificateur **Mirror**), base
aplatie, surface plus régulière (**Remesh** puis **Decimate**), découpe en
pièces. Ce qu'il ne rattrape pas : une forme mal comprise par l'IA (refaire
l'image ou la génération).

---

## 7. Censure et limites

- **ComfyUI ne filtre rien** : tout tourne en local, aucun serveur ne vérifie
  les prompts ni les images.
- **SDXL base** a été entraîné sur des données nettoyées : il ne bloque rien,
  mais il est mauvais sur ce qu'il a peu vu. Les variantes communautaires se
  comportent autrement (voir leur description).
- **Z‑Image‑Turbo** : même principe, il n'y a rien à « décensurer ». Les
  variantes communautaires existent sous deux formes :
  - **fine‑tune** (modèle complet ré-entraîné) : remplace le `.gguf` si une
    version GGUF est publiée, sinon ≈ 12 Go ;
  - **LoRA** (petit fichier) : dans `models/loras/`, nœud
    **LoraLoaderModelOnly** entre **Unet Loader (GGUF)** et la suite, effet
    dosé par `strength`. Fonctionne avec le GGUF.

  Où chercher : Civitai (filtre de modèle de base « Z‑Image Turbo » ; contenus
  adultes visibles seulement avec un compte majeur et l'option activée),
  Hugging Face. Une LoRA ne marche qu'avec **son** modèle de base. Lire la
  licence et la description de chaque fichier.
- **Garder ces images séparées du jeu** : autre `filename_prefix` dans
  **Save Image**, et rien de tout ça dans THE LAST CANDIDATE.
- **Limites réelles** : la loi (aucun contenu sexuel impliquant des mineurs,
  pas de fausses images intimes ou diffamatoires de vraies personnes) et la
  **modération de Roblox** pour tout ce qui va dans le jeu (public jeune).

---

## 8. Dépannage

### Toute la session graphique plante pendant la génération
**Cause** : la carte graphique se bloque (`GPU reset` dans les journaux). Elle
calcule pour ComfyUI **et** affiche le bureau ; quand un calcul dure trop, le
bureau attend, le pilote `amdgpu` réinitialise la carte et la session tombe.

**Voir les journaux** de la session précédente :
```bash
journalctl -b -1 -k | grep -iE 'amdgpu.*(timeout|reset|wedged)'
```
`ring gfx timeout`, `Failed to suspend process`, `GPU reset` = ce cas-là.
(Si l'ordinateur n'a pas redémarré, remplacer `-b -1` par `-b 0`.)

**Trouver l'étape qui plante** : ComfyUI écrit son journal dans
`~/ComfyUI/user/comfyui.log`, qui survit au plantage.
```bash
tail -20 ~/ComfyUI/user/comfyui.log
```
| Dernière ligne avant le plantage | Étape |
|---|---|
| `Requested to load …TEModel` / `CLIP` | Lecture du prompt |
| `Requested to load <modèle>` puis barre `x/8` qui avance | Échantillonnage (KSampler) |
| Barre à `100%` puis `Requested to load AutoencodingEngine` | **VAE Decode** (passage à l'image visible) |

**Solutions, dans l'ordre** :
1. Lancer avec `--lowvram --use-split-cross-attention` (partie 2) et tester en
   768 × 768, 15 steps. **C'est ce qui a réglé le problème avec SDXL.**
2. Si ça plante **juste après 100 %** (VAE Decode), cas rencontré avec
   Z‑Image‑Turbo en 1024 × 1024 :
   - remplacer le nœud **VAE Decode** par **VAE Decode (Tiled)** (par tuiles :
     `tile_size` 512, `overlap` 64). Chaque calcul est plus court, la carte ne
     reste pas bloquée ;
   - si ça plante encore : lancer avec `--cpu-vae` (le décodage passe sur le
     processeur : plus lent, mais sans risque pour la carte).
3. Sinon : modèle plus léger (SD 1.5, SDXL en GGUF) ou image plus petite.

Toujours enregistrer son travail avant un essai.

### Le modèle n'apparaît pas dans la liste
Vérifier qu'il est dans le bon dossier de `~/ComfyUI/models/` (et pas dans
Téléchargements), puis touche **R**.

**Cas d'un `.gguf`** : chaque nœud de chargement ne lit que **son** format.
**Load Diffusion Model** ne liste que les `.safetensors` ; un `.gguf` ne
s'affiche que dans **Unet Loader (GGUF)** (extension ComfyUI‑GGUF). Remplacer
le nœud, ne pas chercher le fichier dans l'ancien.

Vérifier depuis un terminal que ComfyUI voit bien le nœud et le fichier :
```bash
curl -s http://127.0.0.1:8188/object_info/UnetLoaderGGUF
```
Réponse vide `{}` = extension non chargée (redémarrer ComfyUI) ; sinon le nom
du fichier figure dans la liste `unet_name`.

---

## 9. Outils autour

- **LM Studio** : les LLM (Qwen4‑35B‑A3B, Ornith‑1.5‑35B‑A3B…). Peut aider à
  écrire des prompts ; ComfyUI peut l'interroger (serveur sur
  `localhost:1234`) avec un nœud supplémentaire. Ne pas le faire tourner sur la
  carte graphique en même temps que ComfyUI.
- **Blender** : nettoyer les modèles 3D (`flatpak install flathub org.blender.Blender`).

### Faire du code avec ces outils ?
- **ComfyUI n'est pas fait pour écrire du code.** Il a bien des nœuds de texte
  (modèles de workflow *llm_qwen3_text_gen*, *llm_gemma4_text_gen*), mais
  c'est peu pratique : pas d'éditeur, pas d'accès aux fichiers du projet.
- **Pour le code : LM Studio + l'éditeur.** LM Studio a un serveur local
  compatible avec l'API d'OpenAI (`localhost:1234`, onglet **Developer**, ou
  `lms server start` en ligne de commande). Une extension de VS Code qui accepte
  un « serveur compatible OpenAI » ou « LM Studio » (ex. *Continue*) s'y
  branche : discussion sur le fichier ouvert, explications, relecture.
  **Qwen4‑35B‑A3B** est le meilleur des modèles installés pour ça.
- **Luau / Roblox** : un modèle local connaît moins bien Luau et l'API Roblox
  que Python ou JavaScript ; il peut inventer des fonctions. Toujours vérifier
  dans la documentation Roblox. Pour apprendre, s'en servir pour **expliquer
  et relire**, pas pour écrire les scripts du jeu à sa place.
- **Programmer ComfyUI lui-même** (plus tard) : ComfyUI se pilote par son API
  (`http://127.0.0.1:8188`) depuis un script Python, par exemple pour générer
  d'un coup toutes les icônes du jeu avec le même workflow
  (**Workflow → Export (API)** donne le workflow au format attendu). On peut
  aussi écrire ses propres nœuds en Python (`custom_nodes/`).
- Ne pas faire tourner LM Studio et ComfyUI en même temps (mémoire).

---

## Annexe : questions posées

| Question | Réponse |
|---|---|
| Installer ComfyUI sur Linux ; quel modèle utiliser (Qwen4, Ornith) ? | Parties 1, 2 |
| Télécharger le modèle depuis l'application ? | Partie 3 |
| `sd_xl_base_1.0` téléchargé : et ensuite ? | Parties 3, 5 |
| Linux plante quand je lance la génération | Partie 8 |
| Faire un modèle 3D | Partie 6, `ROBLOX_FAQ.md` partie 14 |
| Hunyuan3D, Multiview ou le modèle de 6 Go ? | Partie 4 |
| Un prompt pour un personnage elfique | Partie 5 |
| Où ranger le modèle déjà ? | Partie 3 |
| Le moteur d'image est-il censuré ? | Partie 7 |
| Le modèle 3D est raté à partir de mon portrait | Partie 6 |
| Des modèles plus performants (image, 3D, animation, musique) ? | Parties 1, 4 |
| Les paramètres du KSampler | Partie 5 |
| Améliorer une image de sortie encore trop moyenne | Partie 5 |
| Répartir le modèle entre la carte graphique et la RAM ? | Partie 1 |
| Je ne trouve pas ComfyUI-GGUF (Manager absent) | Partie 2 |
| Quel modèle GGUF prendre ? Où chercher Z-Image-Turbo ? | Partie 4 |
| Le `.gguf` est dans unet mais seul le `.safetensors` est proposé | Partie 8 |
| Le workflow Z-Image-Turbo est un seul bloc, `unet_name` grisé | Parties 4, 5 |
| Peut-on faire du code avec cet outil ? | Partie 9 |
| La génération Z-Image-Turbo plante (après 100 %) | Partie 8 |
| Obtenir un modèle 3D maintenant (Z-Image-Turbo → Hunyuan3D) | Partie 6 |
| Un modèle meilleur pour la modélisation 3D ? | Partie 4 |
| Une modélisation plus fidèle : une astuce avec un GGUF ? | Partie 6 |
| Faire des animations à partir d'un prompt et d'une image ? | Partie 4 |
| Une variante non censurée de Z-Image-Turbo ? | Partie 7 |
| Une première version 3D, puis l'améliorer dans Blender avec Claude ? | Partie 6 |
