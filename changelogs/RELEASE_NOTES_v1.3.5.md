> **Voice Chat & Autoload Refresh Update** — `[NATIVE_UPDATE_REQUIRED]` (updates the `EOSManager` & `LocalizationManager` Autoloads so EOS RTC Voice Chat and all 10-language translations work natively; auto-relaunches after install via `ACTION_MY_PACKAGE_REPLACED`).

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> English — What's New
- 🎙️ **EOS Live Voice Chat Fixed on Android**:
  - Set `HPlatform.rtc_options_background_mode = KeepRoomsAlive` so Android permission dialogs or brief focus changes no longer kick players out of the RTC voice room!
  - Properly calls `query_input_devices_information()` before reading audio devices (and only overrides `set_input_device_settings` when a real device ID is returned) + explicitly enables global RTC receiving (`update_receiving`) on join.
- 👥 **Pause → Players List Fully Visible (Mute, Volume, Kick & Block)**:
  - Removed the original `custom_maximum_size = (800, 140)` clamp from `PlayerPanel` that was squashing the player list under the mic controls — all connected players and moderation buttons (*Mute*, *Volume*, *Kick*, *Block*) are now clearly visible inside the native **Players** submenu!
- 🌍 **Full 10-Language Polish & Consistent Title Case**:
  - Updated **`Players` / `Joueurs`** button casing to match the Pause Menu style across all 10 languages, with every `v1.3.x` feature natively translated in `LocalizationManager`.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Français — Nouveautés
- 🎙️ **Correction complète du Chat Vocal EOS sur Android** :
  - Passage de `HPlatform.rtc_options_background_mode` sur **`KeepRoomsAlive`** afin que les popups système Android (permission micro, etc.) ne déconnectent plus le salon vocal RTC !
  - Appel préalable à `query_input_devices_information()` avant de lister les micros + activation explicite de la réception audio globale (`update_receiving`) à l'entrée du salon.
- 👥 **Liste des joueurs enfin entièrement visible (Mute, Volume, Virer & Bloquer)** :
  - Suppression de la limite héritée `custom_maximum_size = (800, 140)` qui écrasait la liste des joueurs sous les réglages micro — tous les joueurs connectés et les boutons *Mute*, *Volume*, *Virer* et *Bloquer* s'affichent désormais proprement dans le sous-menu natif **Joueurs** !
- 🌍 **Traduction 100 % 10 langues & casse harmonisée** :
  - Bouton **`Joueurs`** / **`Players`** en majuscule initiale + minuscules comme le reste du Menu Pause, et toutes les nouvelles options `v1.3.x` traduites nativement dans les 10 langues.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Español — Novedades
- 🎙️ **Chat de voz EOS corregido en Android**: activado `KeepRoomsAlive` para que los diálogos de permisos de Android no desconecten la sala de voz, consulta previa de micrófonos (`query_input_devices_information`) y recepción de audio global garantizada.
- 👥 **Lista de jugadores totalmente visible** en **Pausa → Jugadores**: eliminada la restricción de `140 px` de altura que ocultaba a los jugadores y los botones de silenciar, volumen, expulsar y bloquear.
- 🌍 **Traducciones completas a los 10 idiomas** y formato uniforme de mayúsculas en el botón **Jugadores**.

---

## 🔒 APK Integrity & VirusTotal
- **File**: `PITT_NATIVE_v1.3.5.apk` (`124,174,501` bytes)
- **SHA-256**: `719d079f5354ebbab6eb4b0cf889fd5b1c7ec808a1e28ba8186e529525d0cca0`
- **VirusTotal**: https://www.virustotal.com/gui/file/719d079f5354ebbab6eb4b0cf889fd5b1c7ec808a1e28ba8186e529525d0cca0
- **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Package ID**: `com.froke.projectpitt` (`versionCode: 17`, `versionName: 1.3.5`)
- **Zero copyrighted assets** & **Zero `Lossless.dll`** included.
