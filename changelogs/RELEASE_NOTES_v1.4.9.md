<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 🎨 Main Menu UI & Co-op Badge Fixes
- **Fixed Raw `MENU_COOP` Key on Active Lobbies**: Properly translates the Co-op button label before appending the active lobby count (e.g. **`Coop (1)`** instead of `MENU_COOP (1)`), and refreshes automatically when changing language.
- **Instant Co-op Count Refresh on Back**: Leaving the Co-op menu back to the Main Menu now immediately re-checks active online lobbies so the `(1)` badge disappears as soon as no games are open.
- **Version Label Safe-Area Shift**: Nudged the bottom-left version label (`V1.4.9`) cleanly inward (`28px+` + Android left Safe Area) so the `V` never clips on rounded screen corners.

### ⚡ Instant OTA `.pck` Hot-Patch
- Existing **`v1.4.8`** players receive this patch automatically inside the app via **`PITT_PATCH_v1.4.9.pck`** (`10.23 MB`) with automatic clean relaunch and zero APK reinstall!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 🎨 Correctifs UI Menu Principal & Badge Coop
- **Correction de `MENU_COOP (1)`** : traduit désormais proprement le bouton Coop avant d'afficher le compteur (ex. **`Coop (1)`**), avec mise à jour automatique lors d'un changement de langue.
- **Actualisation au retour du menu Coop** : quitter le menu Coop relance immédiatement la vérification des salons actifs afin que le badge `(1)` disparaisse dès qu'il n'y a plus de partie ouverte.
- **Décalage du numéro de version (`V1.4.9`)** : léger décalage vers la droite (`≥ 28 px` + Safe Area gauche Android) pour que le `V` ne touche plus la bordure arrondie.

### ⚡ Patch OTA `.pck` Instantané
- Les joueurs déjà en **`v1.4.8`** reçoivent ce patch automatiquement via **`PITT_PATCH_v1.4.9.pck`** (`10,23 Mo`), avec redémarrage propre automatique et sans réinstaller l'APK !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 🎨 Correcciones del Menú Principal y Botón Co-op
- Corregida la clave `MENU_COOP (1)` → **`Coop (1)`**, actualización instantánea del contador al volver desde el menú Co-op y margen derecho/Safe Area en la etiqueta de versión (`V1.4.9`). Parche OTA `.pck` instantáneo para **`v1.4.8`**.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.9.apk` | `124,222,820` bytes (`118.47 MB`) | `5984c17ca0f99731ba7710e555bc343d592bc5f99d028cf73890db14df24f75d` |
| `PITT_PATCH_v1.4.9.pck` | `10,723,632` bytes (`10.23 MB`) | `227f5fc2b41c1bf8814e5d5dd7468a568c9fef884181ca811297321e7abbae27` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/5984c17ca0f99731ba7710e555bc343d592bc5f99d028cf73890db14df24f75d

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.8
PATCH_SHA256=227f5fc2b41c1bf8814e5d5dd7468a568c9fef884181ca811297321e7abbae27
-->
