<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 🛠️ Fixed Android "App Has Stopped Working" Crash on Quit
- **Clean Native Android Exit (`QUIT_APP`)**: Fixed the crash dialog that appeared whenever quitting the game from the **Main Menu** or **Pause Menu** while EOS & Vulkan/LSFG threads were active.
- The game now cleanly closes active Co-op & EOS Metrics sessions, then performs a clean native Android shutdown (`finishAffinity()` + `finishAndRemoveTask()` + `exit(0)`) with **zero crash popups**.

### 📦 APK Update Required (`v1.4.10`)
- Because the native Android Activity (`GodotApp.java`) was updated for clean exit handling, install **`PITT_NATIVE_v1.4.10.apk`** (or accept the in-app OTA update prompt) — all your game data, saves, settings, and `Lossless.dll` are preserved automatically!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 🛠️ Correction du Crash Android « A cessé de fonctionner » en Quittant
- **Fermeture Android native propre (`QUIT_APP`)** : corrige le message *« P.I.T.T NATIVE a cessé de fonctionner »* qui apparaissait en quittant le jeu depuis le **Menu Principal** ou le **Menu Pause** lorsque EOS et Vulkan/LSFG étaient actifs.
- Le jeu ferme maintenant proprement la session Coop & EOS Metrics, puis quitte proprement côté Android (`finishAffinity()` + `finishAndRemoveTask()` + `exit(0)`) **sans aucun popup de crash**.

### 📦 Mise à jour APK (`v1.4.10`)
- Cette version met à jour le lanceur natif Android (`GodotApp.java`) : installez **`PITT_NATIVE_v1.4.10.apk`** (ou acceptez la mise à jour OTA dans le jeu) — toutes vos données, sauvegardes, réglages et `Lossless.dll` sont conservés automatiquement !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 🛠️ Corrección del Cierre Forzoso en Android al Salir del Juego
- Añadido cierre nativo limpio en Android (`QUIT_APP` en `GodotApp.java`) tras cerrar la sesión EOS, eliminando el aviso *"se ha detenido"* al salir desde el Menú Principal o el Menú de Pausa.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.10.apk` | `124,223,556` bytes (`118.47 MB`) | `2dfbd05aa5fbfeff0bcee6597f0c1c8023f1b95ea7c4ba66e9f1c6754423a6fd` |
| `PITT_PATCH_v1.4.10.pck` | `10,724,416` bytes (`10.23 MB`) | `80620e3768442df08fcea0658685e25608929186a8c2f9018a62c34da038adec` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/2dfbd05aa5fbfeff0bcee6597f0c1c8023f1b95ea7c4ba66e9f1c6754423a6fd

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.10
PATCH_SHA256=80620e3768442df08fcea0658685e25608929186a8c2f9018a62c34da038adec
-->
