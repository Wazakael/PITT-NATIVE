<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 🛠️ Fixed Android "App Has Stopped Working" Crash on Quit
- **Clean Native Android Exit (`QUIT_APP`)**: Fixed the crash dialog that appeared whenever quitting the game from the **Main Menu** or **Pause Menu** while EOS & Vulkan/LSFG threads were active.
- The game now cleanly closes active Co-op & EOS Metrics sessions, then performs a clean native Android shutdown (`finishAffinity()` + `finishAndRemoveTask()` + `exit(0)`) with **zero crash popups**.

### 🎮 Fixed Touch `EQUIP` Button Overlap
- Repositioned the contextual touch **`EQUIP`** (`ÉQUIP.`) button so it no longer collides with the neighboring **`DOWN`** (`BAS`) and **`RESET`** touch buttons (`22 px` clean clearance from all buttons).

### 📦 APK Update Required (`v1.4.10`)
- Because the native Android Activity (`GodotApp.java`) was updated for clean exit handling, install **`PITT_NATIVE_v1.4.10.apk`** (or accept the in-app OTA update prompt) — all your game data, saves, settings, and `Lossless.dll` are preserved automatically!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 🛠️ Correction du Crash Android « A cessé de fonctionner » en Quittant
- **Fermeture Android native propre (`QUIT_APP`)** : corrige le message *« P.I.T.T NATIVE a cessé de fonctionner »* qui apparaissait en quittant le jeu depuis le **Menu Principal** ou le **Menu Pause** lorsque EOS et Vulkan/LSFG étaient actifs.
- Le jeu ferme maintenant proprement la session Coop & EOS Metrics, puis quitte proprement côté Android (`finishAffinity()` + `finishAndRemoveTask()` + `exit(0)`) **sans aucun popup de crash**.

### 🎮 Correction de la Collision du Bouton Tactile `ÉQUIP.`
- Repositionnement du bouton tactile contextuel **`ÉQUIP.`** afin qu'il ne chevauche plus les boutons voisins **`BAS`** et **`RESET`** (espacement propre de `22 px` avec tous les autres boutons).

### 📦 Mise à jour APK (`v1.4.10`)
- Cette version met à jour le lanceur natif Android (`GodotApp.java`) : installez **`PITT_NATIVE_v1.4.10.apk`** (ou acceptez la mise à jour OTA dans le jeu) — toutes vos données, sauvegardes, réglages et `Lossless.dll` sont conservés automatiquement !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 🛠️ Corrección del Cierre Forzoso en Android al Salir del Juego
- Añadido cierre nativo limpio en Android (`QUIT_APP` en `GodotApp.java`) tras cerrar la sesión EOS, eliminando el aviso *"se ha detenido"* al salir desde el Menú Principal o el Menú de Pausa.

### 🎮 Corrección de Superposición del Botón Táctil `EQUIP`
- Reposicionado el botón táctil contextual **`EQUIP`** para evitar cualquier colisión con los botones vecinos **`DOWN`** y **`RESET`**.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.10.apk` | `124,223,568` bytes (`118.47 MB`) | `46498e46daa0bb49c4666d6988bf4f66fb44bc81763c6df5f53657cdbdd8b2c9` |
| `PITT_PATCH_v1.4.10.pck` | `10,724,416` bytes (`10.23 MB`) | `9a44f1ae5b468ee128cb2e47a40f20369e7f842ab970a031b0dc50f3d5021fc4` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/46498e46daa0bb49c4666d6988bf4f66fb44bc81763c6df5f53657cdbdd8b2c9

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.10
PATCH_SHA256=9a44f1ae5b468ee128cb2e47a40f20369e7f842ab970a031b0dc50f3d5021fc4
-->
