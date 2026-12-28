<img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> **English** | <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> **Français** | <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> **Español**

> ⚡ **Automatic `.pck` Hot-Patch (`10.19 MB`)** — Existing players on `v1.3.5`–`v1.3.9` receive this update automatically inside the game with **zero Android confirmation** and **instant auto-restart**!

---

## <img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> What's New in v1.3.10

- 🔄 **Instant `.pck` Hot-Reload Cache Fix (`update_checker.gd`)**: Forces Godot's `ResourceLoader` (`CACHE_MODE_REPLACE_DEEP`) to immediately replace cached scenes and scripts (`main_menu.tscn`, `pause_menu.tscn`, `coop_menu.gd`, `coop_players_panel.gd`, `visuals_menu.gd`, `touch_controls_hud.gd`) right after mounting `patch.pck` — eliminating stale RAM scripts on auto-restart without ever needing to force-close the app!
- 🧠 **Smart Updater Fixes**: `MIN_APK_VERSION` now always compares against the true embedded base APK version (`pitt/base_apk_version`), and version comparison now supports 4-part hotfix numbers (`X.Y.Z.W`).

---

## <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> Nouveautés v1.3.10

- 🔄 **Correction Définitive du Cache RAM lors des Patchs `.pck` (`update_checker.gd`)** : Force `ResourceLoader` (`CACHE_MODE_REPLACE_DEEP`) à recharger immédiatement les scènes et scripts patchés (`main_menu.tscn`, `pause_menu.tscn`, `coop_menu.gd`, `coop_players_panel.gd`, `visuals_menu.gd`, `touch_controls_hud.gd`) dès le montage de `patch.pck` — plus jamais d'ancien script bloqué en mémoire lors du redémarrage automatique !
- 🧠 **Amélioration de l'Updater** : `MIN_APK_VERSION` compare toujours contre la vraie version de l'APK de base (`pitt/base_apk_version`), et prise en charge des numéros de version à 4 chiffres (`X.Y.Z.W`) pour les futurs correctifs.

---

## <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> Novedades v1.3.10

- 🔄 **Corrección de Caché RAM en Parches `.pck`**: Fuerza la recarga inmediata de escenas y scripts parcheados (`CACHE_MODE_REPLACE_DEEP`) al reiniciar automáticamente tras un parche `.pck`.
- 🧠 **Mejora del Actualizador**: `MIN_APK_VERSION` usa la versión base real del APK y soporta versiones de 4 dígitos (`X.Y.Z.W`).

---

## 🔒 APK Integrity & VirusTotal

- **Full APK (New Installs)**: `PITT_NATIVE_v1.3.10.apk` (`118.44 MB` / `124,188,937` bytes)
  - **SHA-256**: `a81898cda1aa54449baf92361f2796947763053f4218c5f8b4095313724aa888`
  - **VirusTotal**: https://www.virustotal.com/gui/file/a81898cda1aa54449baf92361f2796947763053f4218c5f8b4095313724aa888
  - **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Automatic Hot-Patch (Existing `v1.3.5`–`v1.3.9` Players)**: `PITT_PATCH_v1.3.10.pck` (`10.19 MB` / `10,688,960` bytes — zero-asset script/UI patch, zero EOS secrets)
  - `PATCH_SHA256=ec6b70d9fa67c87fd750f7cfc2608ba285f42de190a02a43441e1ba42e370b51`
  - `MIN_APK_VERSION=1.3.5`
