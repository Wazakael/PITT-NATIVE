<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 🎮 Touch HUD Alignment & Auto-Migration
- **Right-Edge Alignment**: Shifted the entire bottom-right touch cluster (`+40 px` right) so **`JUMP`**, **`LIGHT`**, and the right column align flush with the top-right **Settings/Pause** button.
- **`EQUIP` Button Cleared**: Positioned **`EQUIP`** (`ÉQUIP.`) cleanly to the **left** of **`CROUCH`** (`BAS`) and **`RESET`**, bottom-aligned with zero overlap (`22–31 px` clearance).
- **Automatic Layout Migration (`layout_version = 2`)**: Existing players with a saved `touch_layout.cfg` automatically receive the new aligned layout while keeping 100% of their personal touch settings (camera sensitivity, opacity, haptics, invert Y, labels).

### ⚡ Mobile CPU Optimization (Touch HUD)
- **Cached `main_camera` lookup**: Eliminates 5 SceneTree group scans per frame (~360–600 lookups/sec on 72–120 Hz screens).
- **Throttled contextual button state polling (`15 Hz`)**: Cuts Touch HUD GDScript CPU overhead by ~80% while keeping button fade animations at full refresh rate with zero input latency.

### 📦 Instant 10 MB OTA Patch (`v1.4.10` → `v1.4.11`)
- Players already on **`v1.4.10`** can update directly in-app via the **10.2 MB `.pck` OTA patch** — no APK reinstall required!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 🎮 Alignement du HUD Tactile & Migration Automatique
- **Alignement bord droit** : tout le bloc de boutons tactiles en bas à droite est décalé de **`+40 px` vers la droite** afin que **`SAUT`** et **`LAMPE`** soient alignés pile sur le bouton **Paramètres/Pause** en haut à droite.
- **Bouton `ÉQUIP.` dégagé** : déplacé proprement à **gauche** de **`BAS`** et **`RESET`**, aligné en bas sans aucun chevauchement (`22 à 31 px` d'espace libre).
- **Migration automatique (`layout_version = 2`)** : les joueurs ayant déjà une config tactile sauvegardée reçoivent automatiquement le nouvel alignement tout en conservant leur sensibilité caméra, opacité, vibrations et réglages.

### ⚡ Optimisation CPU Mobile (HUD Tactile)
- **Mise en cache de `main_camera`** : supprime **5 recherches SceneTree par frame** (~360 à 600/sec en 72–120 Hz).
- **Rafraîchissement des états contextuels cadencé à `15 Hz`** : réduit d'environ **80%** la charge CPU GDScript du HUD tactile tout en gardant des animations fluides et zéro latence de saisie.

### 📦 Patch OTA Instantané de 10 Mo (`v1.4.10` → `v1.4.11`)
- Les joueurs déjà en **`v1.4.10`** reçoivent directement le **patch OTA `.pck` de 10,2 Mo** dans le jeu — aucune réinstallation d'APK nécessaire !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 🎮 Alineación Táctil, Migración Automática y Optimización CPU
- **Alineación a la derecha**: todo el grupo táctil inferior derecho se alinea con el botón superior derecho de **Ajustes/Pausa**, y el botón **`EQUIP`** queda limpiamente a la **izquierda** de **`BAS`** y **`RESET`** sin solapamientos.
- **Migración automática**: aplica la nueva disposición a jugadores existentes manteniendo sensibilidad, opacidad y vibración.
- **Optimización CPU**: caché de `main_camera` y sondeo contextual a `15 Hz` (~80% menos carga CPU en el HUD táctil).

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.11.apk` | `124,224,640` bytes (`118.47 MB`) | `7d7795df81ee6b40383c1fa072576d426be719e80768577de59fe7ac43d434f6` |
| `PITT_PATCH_v1.4.11.pck` | `10,725,536` bytes (`10.23 MB`) | `31c39289cfd0e029a1e962bc5d31ab34c20663b080a6e8f8935b097745330f5d` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/7d7795df81ee6b40383c1fa072576d426be719e80768577de59fe7ac43d434f6

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.10
PATCH_SHA256=31c39289cfd0e029a1e962bc5d31ab34c20663b080a6e8f8935b097745330f5d
-->
