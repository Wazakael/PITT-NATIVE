<p align="center">
  <img src="pitt_native_icon.png" alt="P.I.T.T NATIVE Logo" width="160" />
</p>

<h1 align="center">P.I.T.T NATIVE</h1>

<p align="center">
  <b>Unofficial Native Android (ARM64 Vulkan) Port & Launcher for <i>Project P.I.T.T.</i></b><br/>
  Featuring Standalone <b>Lossless Scaling LSFG 3.1</b> (Zero ADB / Zero Root), <b>Qualcomm SGSR v1 & v2</b>, <b>FSR 1.0 / 2.2</b>, Retro Touch Controls, Gamepad Support & Wi-Fi LAN Co-op.<br/><br/>
  <a href="#-english">🇬🇧 English</a> •
  <a href="#-français">🇫🇷 Français</a> •
  <a href="#-español">🇪🇸 Español</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android%20ARM64-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2%20Vulkan-478CBF?logo=godotengine&logoColor=white" />
  <img src="https://img.shields.io/badge/Frame%20Gen-LSFG%203.1%20(No%20ADB)-F7BA14" />
  <img src="https://img.shields.io/badge/Version-1.1.5-blue" />
  <img src="https://img.shields.io/badge/Author-Wazakael-orange" />
  <a href="https://youtu.be/qTW1iAPc_xo"><img src="https://img.shields.io/badge/YouTube-Watch%20Trailer-FF0000?logo=youtube&logoColor=white" /></a>
</p>

<p align="center">
  <a href="https://youtu.be/qTW1iAPc_xo">
    <img src="https://img.youtube.com/vi/qTW1iAPc_xo/maxresdefault.jpg" alt="Watch P.I.T.T NATIVE v1.0.0 Gameplay Trailer on YouTube" width="760" />
  </a><br/>
  <sub>▶️ <a href="https://youtu.be/qTW1iAPc_xo"><b>Watch the Official 1080p60 Android Gameplay Trailer on YouTube</b></a> (Captured on Snapdragon 8 Elite Gen 5)</sub>
</p>

---

## 🇬🇧 English

### ⚠️ Legal Notice / Disclaimer
- **P.I.T.T NATIVE contains ZERO copyrighted game assets** (no 3D scenes, no textures, no audio, no translations from *Project P.I.T.T.*) and **ZERO `Lossless.dll`**.
- You **must legally own *Project P.I.T.T.* on Steam** and import your own `.zip` or `.rar` archive of the Steam game folder on first launch.
- To enable **Lossless Scaling Frame Generation (LSFG 3.1)**, you **must legally own *Lossless Scaling* on Steam** and supply your own `Lossless.dll` in the in-game settings.
- This is an unofficial community fan port by **Wazakael**, not affiliated with the original developers.

### ✨ Key Features
- **100% Native Android ARM64 Vulkan Engine**: Runs directly on a custom-compiled Godot `4.7.2-stable` Forward+ Vulkan runtime — no PC emulator, no Wine/Box64 overhead.
- **Standalone Lossless Scaling Frame Generation (LSFG 3.1 — x2 / x3 / x4) WITHOUT ADB or Root**:
  - Custom `volk.c` Vulkan loader patch directly chains `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) inside Godot's Vulkan initialization.
  - Import your own `Lossless.dll` directly from Android's file picker in **Settings → PostProcess → Frame Generation (LSFG)**.
  - 1-click **Restart Now** button after changing LSFG mode + safe swapchain drain on Home/Resume.
- **Advanced Mobile Upscaling Suite (All on One Page)**:
  - **Qualcomm Snapdragon GSR v1** (spatial 1-pass shader optimized for Adreno)
  - **Qualcomm Snapdragon GSR v2** (temporal 2-pass Vulkan compute shader with Halton jitter & depth-reconstructed motion vectors)
  - **AMD FSR 1.0** & **AMD FSR 2.2**
  - Quality presets (*Ultra Quality* → *Ultra Performance* + *Custom* slider `33%–100%`) with automatic hiding of incompatible options.
- **Custom FPS Limit (`20–144 FPS`)**: Dial in your exact native base FPS for LSFG (e.g., `60 → 120 FPS` with `x2`, `40 → 120 FPS` with `x3`, `45 → 90 FPS` with `x2`).
- **Low-End Friendly "Potato (CPU)" Mode**: Reduces physics tick rate (`30 Hz`) and increases mesh LOD aggressiveness for entry-level devices.
- **True 20:9 / Edge-to-Edge Fullscreen**: Toggle **"Fill Screen"** live without restarting (`expand` vs `keep`).
- **Custom Retro Touch Controls + Layout Editor + Auto-Switch Gamepad**:
  - Styled to match the game's retro yellow/dark-grey industrial aesthetic.
  - **NEW in v1.1.0 — Full Touch Layout Editor**: Drag every button freely (edge-clamped), resize each button individually (`60%–160%`), adjust global HUD opacity (`30%–100%`), reset or save (`touch_layout.cfg`).
  - Left virtual stick + right-half camera look, tap to grab, double-tap to throw, hold-and-drag Sprint, contextual `ROT` / `RESET` / `DIST` (vertical drag distance) & unlock-gated buttons (`JUMP`, `SPRINT`, `DUCK`), plus a dedicated `X BACK` button inside the Upgrade Terminal.
  - Automatically hides when you press any USB-C / Bluetooth gamepad button and reappears when you touch the screen.
- **NEW in v1.1.0 — 1-Click Quick Graphics Profiles & Bug Report Exporter**:
  - Instant presets (*Potato Low-End CPU*, *Battery Saver 60 FPS*, *Balanced SGSR v2*, *Ultra 120 FPS SGSR v2 + LSFG*) + 1-click **Export Bug Report** (copies full device/Vulkan/LSFG diagnostics to clipboard).
- **NEW in v1.1.2 — Direct In-App OTA Auto-Updater**: Downloads signed APK updates directly in-app with a live progress indicator and launches Android's native installer without opening a browser!
- **Interactive Performance HUD**: Shows real-time **FPS** (with native + generated breakdown for LSFG), **CPU temp / thermal load**, and **Battery % & °C**. Drag anywhere on screen (edge-clamped) and short-tap to toggle **Inline ↔ Compact** layout.
- **Local Wi-Fi (LAN) Multiplayer with UDP Auto-Discovery**: Play co-op on the same Wi-Fi network without Steamworks — lobbies appear automatically with 1-tap join.
- **Full 100% 10-Language Support**: English, Français, Español, Deutsch, Português (BR), Polski, Русский, 中文, 日本語, 한국어 across launcher, all custom settings, touch editor, LAN menu, and game translations.

### 📱 Requirements
- **Android 10+** (ARM64 / `arm64-v8a` only)
- **Vulkan 1.1+ GPU** (Snapdragon Adreno recommended for LSFG 3.1 & SGSR; works on Mali/Xclipse too)
- A legal Steam copy of **Project P.I.T.T.** zipped into a `.zip` or `.rar` file
- *(Optional)* A legal Steam copy of **Lossless Scaling** (`Lossless.dll`) for LSFG 3.1 Frame Generation

### 🚀 Installation Guide
1. Download **`PITT_NATIVE_v1.1.5.apk`** from the [Releases](../../releases) tab and install it.
   > *Note: Google Play Protect may ask to scan the APK since it is sideloaded outside the Play Store. You can verify the SHA-256 checksum in the Release notes.*
2. Compress your Steam `Project P.I.T.T` folder (containing `projectpitt.pck`) into a `.zip` or `.rar` archive and copy it to your phone.
3. Launch **P.I.T.T NATIVE**, pick your language, and tap **"Load Game Data (.zip / .rar)"**.
4. Once extracted, you can optionally delete the source archive — future APK updates will keep your game data, saves, settings, and `Lossless.dll` intact!
5. *(Optional — LSFG 3.1)* Copy `Lossless.dll` from your Steam *Lossless Scaling* folder to your phone, go to **Settings → PostProcess → Frame Generation (LSFG)**, tap **"Choose file (.dll)"**, select **`x2` / `x3` / `x4`**, and tap **"Restart Now"**.

---

## 🇫🇷 Français

### ⚠️ Avertissement Légal
- **P.I.T.T NATIVE ne contient AUCUNE ressource propriétaire du jeu** (aucune scène 3D, texture, musique/son ou traduction de *Project P.I.T.T.*) et **AUCUN `Lossless.dll`**.
- Vous **devez posséder légalement *Project P.I.T.T.* sur Steam** et importer votre propre archive `.zip` ou `.rar` du dossier Steam au premier lancement.
- Pour activer **Lossless Scaling Frame Generation (LSFG 3.1)**, vous **devez posséder légalement *Lossless Scaling* sur Steam** et fournir votre propre `Lossless.dll` dans les paramètres.
- Portage communautaire non officiel créé par **Wazakael**.

### ✨ Fonctionnalités Principales
- **Moteur Android ARM64 Vulkan 100 % natif** : Godot `4.7.2-stable` Forward+ recompilé sur mesure — aucun émulateur PC ni Wine/Box64.
- **Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) autonome SANS ADB ni Root** :
  - Patch C++ `volk.c` qui chaîne directement la couche Vulkan `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) dans Godot.
  - Import de votre propre `Lossless.dll` via le sélecteur Android dans **Paramètres → PostProcess → Frame Generation (LSFG)**.
  - Bouton **« Redémarrer maintenant »** en 1 clic + drainage Vulkan sécurisé au retour bureau.
- **Suite complète d'Upscaling sur une seule page** : **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporel)**, **FSR 1.0**, **FSR 2.2**, paliers de qualité + slider `33 % – 100 %`.
- **Limite de FPS personnalisée (`20 – 144 FPS`)** : réglez exactement vos FPS natifs de base avant multiplication LSFG (ex. `60 → 120 FPS` en `x2`, `40 → 120 FPS` en `x3`).
- **Mode « Potato (CPU) »** : optimisé pour les téléphones d'entrée de gamme (`30 Hz` physique + LOD agressif).
- **Plein écran 20:9 / Edge-to-Edge** : option **« Remplir l'écran »** appliquée en direct sans redémarrage.
- **Contrôles tactiles rétro + Éditeur tactile + Manette (bascule automatique)** :
  - **NOUVEAU en v1.1.0 — Éditeur de disposition tactile** : déplace chaque bouton librement au doigt, redimensionne individuellement (`60 % – 160 %`), règle l'opacité globale (`30 % – 100 %`), réinitialise ou sauvegarde (`touch_layout.cfg`).
  - Interface jaune/gris industriel fidèle au jeu, caméra sur la moitié droite, tap = prendre, double-tap = lancer, sprint maintenu + rotation caméra, boutons contextuels (`ROT`, `RESET`, `DIST`) et boutons débloqués au fil de la progression (`SAUT`, `SPRINT`, `BAS`), + bouton `X RETOUR` dans le terminal d'amélioration.
  - Disparaît automatiquement dès qu'on appuie sur une manette USB-C / Bluetooth et réapparaît au toucher.
- **NOUVEAU en v1.1.0 — Profils rapides en 1 clic, Export de rapport de bug & Vérificateur de mise à jour** :
  - Profils instantanés (*Potato*, *Batterie 60 FPS*, *Équilibré SGSR v2*, *Ultra 120 FPS SGSR v2 + LSFG*), export diagnostic en 1 clic dans le presse-papiers, et bandeau discret de mise à jour GitHub sur le menu principal.
- **HUD de performance interactif** : FPS en direct (natifs + générés LSFG), température CPU et batterie (`%` + `°C`). Déplaçable librement au doigt (bloqué sur les bords) et appui court pour basculer **En ligne ↔ Compact**.
- **Multijoueur local Wi-Fi (LAN) avec découverte UDP automatique** : jouez en coop sur le même réseau Wi-Fi sans Steamworks.
- **10 langues 100 % intégrales** : Français, English, Español, Deutsch, Português, Polski, Русский, 中文, 日本語, 한국어 (lanceur, tous les paramètres, éditeur tactile, LAN et jeu).

### 🚀 Installation
1. Téléchargez et installez **`PITT_NATIVE_v1.1.5.apk`** depuis l'onglet [Releases](../../releases).
2. Compressez votre dossier Steam `Project P.I.T.T` (contenant `projectpitt.pck`) en `.zip` ou `.rar` et copiez-le sur votre téléphone.
3. Lancez **P.I.T.T NATIVE**, choisissez votre langue et appuyez sur **« Charger les données du jeu (.zip / .rar) »**.
4. Une fois extrait, vous pouvez supprimer l'archive d'origine — les futures mises à jour conserveront vos données, sauvegardes, réglages et `Lossless.dll`.
5. *(Optionnel — LSFG 3.1)* Copiez `Lossless.dll` (Steam) sur votre téléphone → **Paramètres → PostProcess → Frame Generation (LSFG)** → **« Choisir le fichier (.dll) »** → sélectionnez **`x2` / `x3` / `x4`** → **« Redémarrer maintenant »**.

---

## 🇪🇸 Español

### ⚠️ Aviso Legal
- **P.I.T.T NATIVE NO incluye ningún recurso propietario del juego** (sin escenas 3D, texturas, audio ni traducciones de *Project P.I.T.T.*) ni **`Lossless.dll`**.
- Debes **poseer legalmente *Project P.I.T.T.* en Steam** e importar tu propio archivo `.zip` o `.rar` de la carpeta del juego en el primer inicio.
- Para activar **Lossless Scaling Frame Generation (LSFG 3.1)**, debes **poseer legalmente *Lossless Scaling* en Steam** y seleccionar tu propio `Lossless.dll` en los ajustes.
- Port comunitario no oficial creado por **Wazakael**.

### ✨ Características Principales
- **Motor Nativo Android ARM64 Vulkan**: Godot `4.7.2-stable` Forward+ compilado a medida, sin emuladores de PC ni Wine/Box64.
- **Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) autónomo SIN ADB ni Root**:
  - Parche C++ en `volk.c` que encadena directamente la capa Vulkan `libVkLayer_LS_frame_generation.so` (`lsfg-vk`).
  - Importación de tu propio `Lossless.dll` desde el selector de archivos de Android en **Ajustes → PostProcess → Frame Generation (LSFG)** + botón **« Reiniciar ahora »** en 1 toque.
- **Upscaling móvil unificado**: **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporal)**, **FSR 1.0**, **FSR 2.2** y deslizador de escala `33% – 100%`.
- **Límite de FPS personalizado (`20 – 144 FPS`)**: configura exactamente tus FPS base antes de multiplicar con LSFG (ej. `60 → 120 FPS` con `x2`, `40 → 120 FPS` con `x3`).
- **Modo « Potato (CPU) »**: pensado para teléfonos de gama baja (`30 Hz` de física + LOD agresivo).
- **Pantalla completa 20:9 / Edge-to-Edge**: opción **« Fill Screen »** en tiempo real sin reiniciar.
- **Controles táctiles retro + Editor táctil + Mando automático**: mueve y redimensiona cada botón (`60%–160%`), ajusta la opacidad (`30%–100%`), diseño industrial retro, cámara en la mitad derecha, toque = agarrar, doble toque = lanzar, botones contextuales y cambio automático entre mando USB-C/Bluetooth y pantalla táctil.
- **NUEVO en v1.1.0**: **Perfiles gráficos rápidos en 1 toque**, **Exportar informe de error** al portapapeles, **Aviso automático de actualizaciones de GitHub** y **100% traducido a los 10 idiomas**.
- **HUD de rendimiento interactivo**: FPS en vivo (nativos + generados), temperatura de CPU y batería. Arrastrable con el dedo y toque corto para alternar **En línea ↔ Compacto**.
- **Multijugador local Wi-Fi (LAN) con detección UDP automática** y soporte completo para **10 idiomas**.

### 🚀 Instalación
1. Descarga e instala **`PITT_NATIVE_v1.1.5.apk`** desde [Releases](../../releases).
2. Comprime tu carpeta de Steam `Project P.I.T.T` (con `projectpitt.pck`) en `.zip` o `.rar` y pásala al teléfono.
3. Abre **P.I.T.T NATIVE**, elige tu idioma y pulsa **« Cargar datos del juego (.zip / .rar) »**.
4. *(Opcional — LSFG 3.1)* Copia tu `Lossless.dll` de Steam al teléfono → **Ajustes → PostProcess → Frame Generation (LSFG)** → **« Elegir archivo (.dll) »** → elige **`x2` / `x3` / `x4`** → **« Reiniciar ahora »**.

---

## 🛠️ Building the Custom Godot 4.7.2 LSFG Runtime from Source
```bash
git clone --depth 1 --branch 4.7.2-stable https://github.com/godotengine/godot.git
cd godot
git apply /path/to/patches/godot_4.7.2_lsfg_volk.patch
python misc/scripts/install_swappy_android.py
scons platform=android arch=arm64 target=template_release swappy=yes use_volk=yes production=yes debug_symbols=no -j16
```

## 💻 Tech Stack & Languages
- **GDScript** — Android launcher, 10-language UI, retro touch controls, interactive performance HUD, SGSR v2 compositor, LAN multiplayer & Steamworks offline stubs
- **Java (Android SDK / SAF)** — `GodotApp.java` native `.zip`/`.rar` (`7-Zip-JBinding`) & `Lossless.dll` SAF importer, hardware telemetry, high refresh rate & 1-click LSFG restart
- **C / Vulkan (`volk.c`)** — Custom Godot `4.7.2-stable` Vulkan loader patch chaining `libVkLayer_LS_frame_generation.so` (`LSFG 3.1`) directly without ADB or Root + safe `waitIdle()` swapchain drain
- **GLSL / Godot Shading Language** — Qualcomm Snapdragon GSR v1 (spatial) & GSR v2 (temporal 2-pass Vulkan compute shaders)

## 👥 Contributors
- **[@Wazakael](https://github.com/Wazakael)** — Creator & Lead Maintainer (Android ARM64 port, Zero-ADB LSFG 3.1 integration, Qualcomm SGSR v1/v2, retro touch controls, LAN co-op & launcher)

## ❤️ Credits & Transparency
- **Android Port, Launcher, SGSR v1/v2 Shaders, Touch UI, LAN & Zero-ADB LSFG Integration**: **Wazakael**
- **AI Development Assistance**: Developed with assistance from **Google Gemini** & **Antigravity** (Vulkan `volk.c` layer patch, SGSR shader porting, Android SAF launcher & GDScript optimizations)
- **Original Game**: *Project P.I.T.T.* developers
- **Vulkan Frame Generation Layer**: `lsfg-vk` / `lsfg-vk-android`
- **Archive Extraction**: `7-Zip-JBinding-4Android`
