# P.I.T.T NATIVE — v1.1.0 (Android ARM64 Vulkan)

> **SHA-256 (`PITT_NATIVE_v1.1.0.apk`)**: `8C41B4A6132A83C40E8F342D334E2C7D15E0AFA9621C536F8A5A8D58B5AC4491`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/8c41b4a6132a83c40e8f342d334e2c7d15e0afa9621c536f8a5a8d58b5ac4491  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place Update**: Install directly over `v1.0.0` — keeps all extracted Steam game data, saves, settings, and `Lossless.dll` intact!  
> **Contains ZERO copyrighted game assets & ZERO `Lossless.dll`** — requires your own legal Steam files.

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's New in v1.1.0

### 🎮 Touch Layout Editor (Drag, Resize & Opacity)
- New **"Customize Touch Layout"** button in **Settings → General** (accessible from both Main Menu and Pause Menu).
- **Drag any of the 8 retro touch buttons** anywhere on screen with automatic edge-clamping.
- **Per-button scale slider (`60%–160%`)** with live resize & selection highlight frame.
- **Global Touch HUD opacity slider (`30%–100%`)**, 1-tap **Reset**, and persistent saving in `touch_layout.cfg`.

### ⚡ 1-Click Quick Graphics Profiles & Bug Report Exporter
- New **Quick Profile** selector at the top of **Settings → PostProcess**:
  - **Potato (Low-End CPU)** — `30 Hz` physics, Retro `360p`, `AA OFF`, `60 FPS`
  - **Battery Saver (60 FPS)** — `Low`, Retro `720p`, `AA OFF`, `16x Aniso`, `60 FPS`
  - **Balanced (SGSR v2)** — `Medium`, Qualcomm SGSR v2 (`Quality 67%`), `60 FPS`
  - **Ultra 120 FPS (SGSR v2 + LSFG)** — `High`, Qualcomm SGSR v2 (`Balanced 59%`), `60 FPS` base cap + `LSFG x2` (when `Lossless.dll` is installed)
- New **"Export Bug Report"** button in **Settings → General**: generates a clean diagnostic summary (app version, Godot version, device model, CPU, Vulkan GPU adapter, graphics settings, live LSFG status), saves it to `pitt_bug_report.txt`, and copies it straight to the Android clipboard for easy GitHub Issue reporting.

### 🔔 Automatic GitHub Update Checker
- Lightweight, non-blocking check against `Wazakael/PITT-NATIVE` Releases once per session on the Main Menu.
- Displays a discreet industrial banner with a **Download** button only when a newer version is available (100% silent if offline or up-to-date).

### 🌍 100% 10-Language Coverage & Enhanced LAN Wi-Fi Discovery
- Every custom setting, quick profile, touch editor control, bug report toast, update banner, and LAN co-op label is now fully translated into all **10 languages** (`English`, `Français`, `Español`, `Deutsch`, `Português`, `Polski`, `Русский`, `中文`, `日本語`, `한국어`).
- Fixed first-run OS auto-detection for Japanese (`ja → jp`) and Portuguese (`pt → pt-br`).
- Added live **"Scanning Wi-Fi for LAN games..."** status indicator in the Co-op LAN menu alongside UDP auto-discovery.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Nouveautés de la v1.1.0

### 🎮 Éditeur de disposition tactile complet
- Nouveau bouton **« Personnaliser le tactile »** dans **Paramètres → Général** (accessible depuis le menu principal et en pause).
- **Déplacement libre au doigt** des 8 boutons rétro (avec blocage automatique sur les bords de l'écran).
- **Redimensionnement individuel (`60 % – 160 %`)**, **opacité globale (`30 % – 100 %`)**, bouton **Réinitialiser** et sauvegarde persistante dans `touch_layout.cfg`.

### ⚡ Profils graphiques rapides en 1 clic & Export de rapport de bug
- Nouveau sélecteur **Profil Rapide** en haut de **Paramètres → PostProcess** (*Potato*, *Batterie 60 FPS*, *Équilibré SGSR v2*, *Ultra 120 FPS SGSR v2 + LSFG*).
- Nouveau bouton **« Exporter un rapport de bug »** dans **Paramètres → Général** : génère un rapport complet (appareil, GPU Vulkan, réglages, statut LSFG) et le copie automatiquement dans le presse-papiers.

### 🔔 Vérification automatique des mises à jour GitHub
- Vérification silencieuse et non-bloquante sur `Wazakael/PITT-NATIVE` au menu principal : affiche un bandeau discret avec bouton **Télécharger** uniquement lorsqu'une version plus récente sort.

### 🌍 Traductions 100 % complètes (10 langues) & LAN Wi-Fi amélioré
- Tous les paramètres personnalisés, profils rapides, éditeur tactile, LAN et messages système sont désormais traduits dans les **10 langues** du jeu (avec correction auto-détection `ja` / `pt`).
- Indicateur actif **« Recherche de parties Wi-Fi LAN... »** ajouté au menu Coop LAN.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Novedades de la v1.1.0

- **🎮 Editor táctil completo** (**Ajustes → General → Personalizar botones**): arrastra libremente los 8 botones, cambia el tamaño individual (`60%–160%`), ajusta la opacidad (`30%–100%`), restablece y guarda en `touch_layout.cfg`.
- **⚡ Perfiles gráficos rápidos en 1 toque** (*Potato*, *Ahorro batería 60 FPS*, *Equilibrado SGSR v2*, *Ultra 120 FPS SGSR v2 + LSFG*) + botón **« Exportar informe de error »** (copia el diagnóstico Vulkan/LSFG al portapapeles).
- **🔔 Comprobador automático de actualizaciones de GitHub**: aviso discreto en el menú principal cuando haya una nueva versión disponible.
- **🌍 Traducción 100 % completa a los 10 idiomas** e indicador activo de escaneo Wi-Fi LAN.
