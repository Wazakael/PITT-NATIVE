<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 📱 True Per-Device Display Edges (Square vs Rounded Screens)
- **Hardware Corner & Cutout Detection**: `GodotApp.java` now queries real Android `DisplayCutout` and `RoundedCorner` (API 31+) radii and enables `LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS`.
- **Square-Screen Phones (e.g. Nubia Z80 Ultra)**: Zero forced rounded-corner padding — HUD, `$` counter, Perf bar, Leaderboard, Version tag, and Touch controls sit crisp and flush near the true edges.
- **Rounded / Punch-Hole Phones**: Margins adapt dynamically to each phone's exact corner radius and camera cutout.

### 🌡️ Fixed Persistent CPU Overheating After Changing Graphics Settings
- **Enforced Android Shadow Distance-Fade**: Fixed a bug where booting directly into **Medium/High** (instead of toggling from Low) left `distance_fade_shadow` disabled, causing every light in the map to cast infinite-range shadows (while explicitly preserving the iconic **`maw_light`** red Pit halo!).
- **16-Bit Shadow Atlas on Medium + 48×48 Flagship Volumetric Fog**: Cuts shadow memory bandwidth in half on Medium and keeps the red halo above the Pit smooth while trimming ~44% of volumetric voxels vs `64×64`.
- **Immediate SGSR v2 VRAM Release**: Turning off SGSR v2 now immediately frees its 4 `RGBA16F` compute textures on the render thread.
- **`VSYNC_MAILBOX` + Unlimited FPS Guard**: Caps `Engine.max_fps` to the screen's real refresh rate when V-Sync is active so Unlimited FPS cannot spin the CPU/GPU at 100% discarding frames.

### 🚀 Automatic GPU Graphics Profiles (Qualcomm, MediaTek, Exynos, Pixel)
- **Up to POCO M8 Pro 5G (Adreno 810 & mid/low GPUs)**: Keeps the lightweight base profile (**Low + Retro PSX 720p**).
- **Above POCO M8 Pro 5G — Qualcomm (Adreno 740/750/825/830/840/850+)**: Automatically selects **Qualcomm SGSR v2** (`50%` High-End / `55%` Flagship) + **Medium** graphics + **16x Anisotropic**.
- **Above POCO M8 Pro 5G — Non-Qualcomm (MediaTek Immortalis-G715/G720/G925, Samsung Exynos Xclipse 940/950/960, Google Pixel 8/9/10 Tensor, Huawei Maleoon 920+)**: Automatically switches to **AMD FSR 2.2** (`50%–55%`) + **Medium** graphics + **16x Anisotropic**.
- Available automatically on first launch, via **Reset Graphics Defaults**, and as a 1-click **`Auto: ...`** entry in **Quick Profiles**.

### 📦 APK Update Required (`v1.4.12`)
- Because native Android display-edge detection was added to `GodotApp.java`, install **`PITT_NATIVE_v1.4.12.apk`** (all your saves, game data, settings, and `Lossless.dll` are preserved automatically).

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 📱 Bords d'Écran Dynamiques par Téléphone (Écrans Carrés vs Arrondis)
- **Détection matérielle réelle** : `GodotApp.java` lit désormais les vrais `DisplayCutout` et `RoundedCorner` (API 31+) du téléphone et active `LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS`.
- **Écrans carrés sans poinçon (ex. Nubia Z80 Ultra)** : plus de marges arrondies forcées — le HUD, les `$`, la barre Perf, le Top 50, le numéro de version et les boutons tactiles épousent les vrais bords carrés.
- **Écrans arrondis / poinçonnés** : adaptation automatique au rayon réel des coins et de l'encoche de chaque appareil.

### 🌡️ Correction Définitive de la Chauffe CPU (> 60 °C) après Modification des Réglages
- **Distance-fade des ombres systématique** : corrige le bug où relancer directement en **Moyen/Élevé** (sans passer par Bas) laissait `distance_fade_shadow` désactivé sur toutes les lumières de la carte (tout en préservant intégralement le **halo rouge `maw_light`** au-dessus du trou !).
- **Ombres 16-bit en Moyen + Brouillard volumétrique 48×48 sur Flagship** : divise par 2 la bande passante d'ombres en Moyen et conserve un halo rouge lisse au-dessus du trou avec ~44 % de voxels en moins que `64×64`.
- **Libération immédiate VRAM SGSR v2** : les 4 textures `RGBA16F` sont libérées dès que SGSR v2 est désactivé.
- **Sécurité `VSYNC_MAILBOX` + FPS Illimité** : plafonne proprement au taux de rafraîchissement réel de l'écran quand la V-Sync est active pour éviter que le CPU/GPU tourne à 100 % dans le vide.

### 🚀 Profils Graphiques Automatiques selon le GPU (Qualcomm, MediaTek, Exynos, Pixel)
- **Jusqu'au niveau du POCO M8 Pro 5G (Adreno 810 et inférieur)** : conserve la configuration de base (**Bas + Retro PSX 720p**).
- **Au-dessus — Qualcomm (Adreno 740/750/825/830/840/850+)** : applique automatiquement **Qualcomm SGSR v2** (`50 %` haut de gamme / `55 %` flagship) + **Graphismes Moyen** + **Anisotrope 16x**.
- **Au-dessus — Non-Qualcomm (MediaTek Immortalis-G715/G720/G925, Samsung Exynos Xclipse 940/950/960, Google Pixel 8/9/10 Tensor, Huawei Maleoon 920+)** : bascule automatiquement sur **AMD FSR 2.2** (`50 %–55 %`) + **Graphismes Moyen** + **Anisotrope 16x**.
- Disponible automatiquement au premier lancement, via **Réinitialiser les réglages**, et en 1 clic via **`Auto : ...`** dans **Profils rapides**.

### 📦 Mise à jour APK (`v1.4.12`)
- Installez **`PITT_NATIVE_v1.4.12.apk`** pour bénéficier de la détection native des bords d'écran (`GodotApp.java`) — toutes vos sauvegardes, données et réglages sont conservés !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 📱 Bordes de Pantalla Reales, Corrección Térmica CPU y Perfiles Auto por GPU
- **Bordes reales por dispositivo**: lectura nativa de `DisplayCutout` y `RoundedCorner` (API 31+) — sin márgenes redondeados falsos en pantallas cuadradas (Nubia Z80 Ultra) y ajuste exacto en pantallas curvas.
- **Corrección térmica CPU**: distancia de sombras forzada en Android, sombras 16-bit en Medio, niebla volumétrica 32×32, liberación inmediata de texturas SGSR v2 y tope seguro en `VSYNC_MAILBOX`.
- **Perfiles automáticos por GPU**: config base hasta POCO M8 Pro 5G (Adreno 810); por encima, **SGSR v2** en Qualcomm y **FSR 2.2** en MediaTek/Exynos/Pixel con gráficos en **Medio**.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.12.apk` | `124,229,928` bytes (`118.47 MB`) | `b426f737a1c90c34be6a5c0c54ee5ab35feb50e75a852624820b1ad351231be8` |
| `PITT_PATCH_v1.4.12.pck` | `10,730,912` bytes (`10.23 MB`) | `b54392e9243e35b2e2efcb46899aac1d54dc662145ae441547c9217867d74900` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/b426f737a1c90c34be6a5c0c54ee5ab35feb50e75a852624820b1ad351231be8

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.12
PATCH_SHA256=b54392e9243e35b2e2efcb46899aac1d54dc662145ae441547c9217867d74900
-->
