# P.I.T.T NATIVE v1.2.2 — Custom FPS Fix, Full Touch Sandbox, Android Back & QoL Pack

> **In-App OTA Updater**: Players on `v1.1.2+` can update directly from the Main Menu or **Settings → General → Check for Updates**.

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> English — What's New
- **Fixed Custom FPS Limit (`5 FPS` lock & hidden slider)**:
  - Fixed Godot `OptionButton` ID collision (`CUSTOM_FPS_ID = 9999`) so selecting **Custom** immediately reveals the **`20–144+ FPS` slider** with live `Base → LSFG` preview and applies your exact chosen FPS limit.
  - Added an automatic startup safety guard in `PostProcessManager.apply_fps_limit()` that rescues any saved `< 20 FPS` limit back to `60 FPS`.
- **Full Touch Support for Sandbox Mode & All Overlays**:
  - Added a dedicated contextual **`SANDBOX`** touch medallion (visible only when playing in Sandbox Mode, right beside Pause) to open/close the Sandbox Panel by touch.
  - Extended the **`X BACK`** overlay button (now translated in all **10 languages**) to appear whenever **any** overlay is open (**Upgrade Terminal** *and* **Sandbox Panel**).
- **Native Android Back Gesture / Button Support**:
  - Swiping Back or pressing Android's Back button now cleanly closes overlays (Upgrade Terminal, Sandbox Panel, Touch Layout Editor), navigates back through menus, or pauses gameplay without accidentally exiting from the Main Menu.
- **Universal Multilingual Font Fallback on Touch HUD**:
  - Added a `SystemFont` fallback behind `PublicPixel` so accented Latin characters (`É`, `Ü`, `Ż`) and Cyrillic / CJK scripts (`RU`, `CN`, `JP`, `KO`) render crisply on every touch button with zero missing glyphs (`□`).
- **New Touch & Comfort Settings (Settings → General)**:
  - **Touch Camera Sensitivity + Touch Invert Y-Axis** grouped together and strictly decoupled from Gamepad controls (*Controls* menu stays dedicated to Gamepad/Mouse).
  - **Touch Button Labels** toggle (switch between icons + text or ultra-clean icon-only mode).
  - **Perf HUD Quick Position** (`Top-Left`, `Top-Center`, `Top-Right`, `Bottom-Left`) to keep the performance bar clear of camera punch-holes/notches, in addition to free finger drag.
  - **Double-Tap Perf HUD for Live RAM + VRAM (`RAM xxxM VRAM xxxM`)**: single tap still switches Horizontal ↔ Compact layout, drag moves the bar freely, and **double-tap** toggles detailed RAM + VRAM usage!
  - **1-Click Export Save Backup** button: exports a timestamped copy of your `.save` & `.cfg` files directly to `Download/PITT_NATIVE_Backups/` (no root required).
  - **Smart Solo Auto-Pause**: automatically opens the Pause Menu when switching apps or receiving a call in Solo mode (never interrupts active Wi-Fi LAN Co-op sessions).

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Français — Nouveautés & Correctifs
- **Correction de la Limite FPS Personnalisée (`5 FPS` et barre masquée)** :
  - Correction de l'identifiant du menu déroulant (`CUSTOM_FPS_ID = 9999`) : choisir **Personnalisé** affiche immédiatement la **barre `20–144+ FPS`** avec aperçu `Base → LSFG`.
  - Garde-fou automatique au démarrage : toute sauvegarde bloquée sous `20 FPS` est automatiquement remise à `60 FPS`.
- **Mode Sandbox 100 % jouable au tactile & Bouton `X RETOUR` universel** :
  - Ajout d'un bouton tactile **`SANDBOX`** discret (visible uniquement en mode Sandbox, à côté de Pause) pour ouvrir le panneau Sandbox au doigt.
  - Le bouton **`X RETOUR`** (désormais traduit dans les **10 langues**) s'affiche maintenant sur **tous les overlays** (Terminal d'améliorations **et** Panneau Sandbox).
- **Geste / Bouton Retour natif Android** :
  - Le geste ou bouton Retour d'Android ferme proprement les overlays, l'éditeur tactile, revient en arrière dans les menus ou met en pause en jeu.
- **Police Fallback multilingue sur le HUD tactile** :
  - Ajout d'une police système de secours derrière `PublicPixel` pour afficher sans aucun carré `□` les accents (`É`, `Ü`, `Ż`) et les alphabets cyrillique / chinois / japonais / coréen.
- **Nouvelles options de confort (Paramètres → Général)** :
  - **Sensibilité caméra tactile + Inverser l'axe Y (Tactile)** regroupés ensemble et totalement indépendants de la manette (le menu *Commandes* reste dédié à la manette/souris).
  - **Texte des boutons tactiles (ON/OFF)** pour un mode icônes seules ultra-épuré.
  - **Position rapide du HUD Perf** (`Haut-Gauche / Haut-Centre / Haut-Droite / Bas-Gauche`) anti-poinçon caméra.
  - **Double-tap sur la barre Perf HUD pour afficher `RAM xxxM VRAM xxxM`** : un appui court change toujours le format (Horizontal ↔ Compact), maintenir déplace toujours la barre, et le **double-tap** active/désactive l'affichage détaillé RAM + VRAM !
  - **Exporter ma sauvegarde** en 1 clic vers `Download/PITT_NATIVE_Backups/` (sans root).
  - **Auto-Pause intelligente en Solo** lors d'un appel ou retour bureau (désactivée en Co-op LAN pour ne pas désynchroniser la partie).

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Español — Novedades y Correcciones
- **Corregido el Límite de FPS Personalizado (`5 FPS` y barra oculta)** + rescate automático a `60 FPS` si se guardó `< 20 FPS`.
- **Soporte táctil completo para Modo Sandbox**: botón táctil **`SANDBOX`** + botón **`X VOLVER`** traducido a los **10 idiomas** en todos los overlays (Terminal de mejoras y Panel Sandbox).
- **Gesto / Botón Atrás nativo de Android** para cerrar paneles, volver en los menús o pausar la partida.
- **Fuente de respaldo multilingüe** en el HUD táctil (sin cuadros `□` en acentos, cirílico, chino, japonés o coreano).
- **Nuevos ajustes en General**: **Invertir eje Y (Táctil)**, **Texto en botones táctiles (ON/OFF)**, **Posición rápida del HUD Perf** (anti-notch) + indicador **`RAM xxxM`**, **Exportar copia de partida** a `Download/PITT_NATIVE_Backups/` y **Auto-Pausa en Solitario** al cambiar de app o recibir una llamada.

---

## 🔒 APK Integrity & VirusTotal
- **File**: `PITT_NATIVE_v1.2.2.apk` (`92,046,760` bytes)
- **SHA-256**: `d7ce744b110270ccd29c52d5547c19c134cbf7383713dd2bfb0cae61c0e21db9`
- **VirusTotal**: https://www.virustotal.com/gui/file/d7ce744b110270ccd29c52d5547c19c134cbf7383713dd2bfb0cae61c0e21db9
- **Package ID**: `com.froke.projectpitt` (`versionCode: 11`, `versionName: 1.2.2`)
- **Zero copyrighted assets** & **Zero `Lossless.dll`** included.
