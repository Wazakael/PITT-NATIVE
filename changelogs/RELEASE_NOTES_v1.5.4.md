<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 📱 Fixed Interlaced / Doubled-Line Graphics Bug on Legacy ARM Mali & PowerVR GPUs (e.g. POCO M4 Pro 4G)
- **Automatic OpenGL ES 3 Compatibility Renderer (`GodotApp.java`)**: Automatically detects legacy ARM Mali GPUs (MediaTek Helio G85/G88/G95/G96/G99, Dimensity 700–900 / Mali-G57/G68/G77/G78, Unisoc, low-end Exynos, PowerVR) and launches cleanly in **OpenGL ES 3** (`--rendering-driver opengl3`), completely eliminating the horizontal scanline doubling / interlacing artifacts caused by old Mali Vulkan Forward+ drivers.
- **Safe FIFO V-Sync on Mali / PowerVR**: Uses standard `VSYNC_ENABLED` (FIFO) on Mali, PowerVR, and OpenGL ES 3 devices to prevent Vulkan swapchain presentation glitches, while keeping `VSYNC_MAILBOX` on Qualcomm Adreno & modern flagships.
- **Zero Impact on Snapdragon / Modern Flagships**: Adreno (Nubia Z80 Ultra, POCO M8 Pro 5G, etc.) and flagship Immortalis/Xclipse GPUs continue running full **Vulkan Forward+ + SGSR v2 / FSR 2.2 + LSFG 3.1**.

### 🎨 Main Menu Button Spacing Polish
- Adjusted vertical spacing & font sizing on the Main Menu so the **Statistics** button sits cleanly between **Coop** and **Options** with zero overlap.

### 📦 APK Update Required (`v1.5.4`)
- Install **`PITT_NATIVE_v1.5.4.apk`** (or accept the in-app OTA update prompt) to get native `GodotApp.java` Mali-G57 / PowerVR compatibility — all your saves, game data, settings, and `Lossless.dll` are preserved automatically!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 📱 Correction du Bug d'Affichage Dédoublé sur Anciens GPU ARM Mali & PowerVR (ex. POCO M4 Pro 4G)
- **Bascule automatique OpenGL ES 3 (`GodotApp.java`)** : détecte automatiquement les anciens GPU ARM Mali (MediaTek Helio G85/G88/G95/G96/G99, Dimensity 700–900 / Mali-G57/G68/G77/G78, Unisoc, Exynos entrée de gamme, PowerVR) et démarre proprement en **OpenGL ES 3** (`--rendering-driver opengl3`), supprimant totalement le bug de lignes horizontales dédoublées dû aux anciens pilotes Vulkan Mali.
- **V-Sync FIFO sécurisée sur Mali / PowerVR** : utilise `VSYNC_ENABLED` (FIFO) sur Mali, PowerVR et OpenGL ES 3 pour éviter toute corruption du swapchain, tout en gardant `VSYNC_MAILBOX` sur Qualcomm Adreno et flagships récents.
- **Aucun impact sur Snapdragon / Flagships** : les GPU Adreno (Nubia Z80 Ultra, POCO M8 Pro 5G…) et flagships récents restent en **Vulkan Forward+ + SGSR v2 / FSR 2.2 + LSFG 3.1**.

### 🎨 Espacement du Menu Principal
- Ajustement de l'espacement vertical dans le Menu Principal pour que le bouton **Statistiques** ne chevauche plus **Coop** ni **Options**.

### 📦 Mise à jour APK (`v1.5.4`)
- Installez **`PITT_NATIVE_v1.5.4.apk`** (ou acceptez la mise à jour OTA dans le jeu) pour bénéficier de la compatibilité native Mali-G57 / PowerVR — toutes vos sauvegardes, données, réglages et `Lossless.dll` sont conservés !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 📱 Corrección de Líneas Duplicadas en GPU ARM Mali / PowerVR Antiguas (ej. POCO M4 Pro 4G)
- **Modo automático OpenGL ES 3 (`GodotApp.java`)**: detecta GPU Mali antiguas (Helio G85–G99, Dimensity 700–900 / Mali-G57/G68/G77/G78, PowerVR) y usa OpenGL ES 3 + V-Sync FIFO sin artefactos.
- **Menú Principal**: espaciado corregido para que **Estadísticas** no se solape con **Coop** y **Opciones**.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.5.4.apk` | `124,247,243` bytes (`118.49 MB`) | `c07571368308ee31aad83feda18ce5e9eb251688e99d41b96cd6991fc58b1acc` |
| `PITT_PATCH_v1.5.4.pck` | `10,741,684` bytes (`10.24 MB`) | `bbd0db839646909b091d587f0b56a4448f55488051482e870f893140368ba079` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/c07571368308ee31aad83feda18ce5e9eb251688e99d41b96cd6991fc58b1acc

<!-- OTA_METADATA
MIN_APK_VERSION=1.5.4
PATCH_SHA256=bbd0db839646909b091d587f0b56a4448f55488051482e870f893140368ba079
-->
