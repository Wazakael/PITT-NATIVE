<p align="center">
  <img src="pitt_native_icon.png" alt="P.I.T.T NATIVE Logo" width="160" />
</p>

<h1 align="center">P.I.T.T NATIVE</h1>

<p align="center">
  <b>Unofficial Native Android (ARM64 Vulkan) Port & Launcher for <i>Project P.I.T.T.</i></b><br/>
  Featuring Standalone <b>Lossless Scaling LSFG 3.1</b> (Zero ADB / Zero Root), <b>Qualcomm SGSR v1 & v2</b>, <b>FSR 1.0 / 2.2</b>, Retro Touch Controls, Gamepad Support & Wi-Fi LAN Co-op.<br/><br/>
  <a href="#-english">ðŸ‡¬ðŸ‡§ English</a> â€¢
  <a href="#-franÃ§ais">ðŸ‡«ðŸ‡· FranÃ§ais</a> â€¢
  <a href="#-espaÃ±ol">ðŸ‡ªðŸ‡¸ EspaÃ±ol</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Android%20ARM64-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2%20Vulkan-478CBF?logo=godotengine&logoColor=white" />
  <img src="https://img.shields.io/badge/Frame%20Gen-LSFG%203.1%20(No%20ADB)-F7BA14" />
  <img src="https://img.shields.io/badge/Version-1.0.0-blue" />
  <img src="https://img.shields.io/badge/Author-Wazakael-orange" />
</p>

---

## ðŸ‡¬ðŸ‡§ English

### âš ï¸ Legal Notice / Disclaimer
- **P.I.T.T NATIVE contains ZERO copyrighted game assets** (no 3D scenes, no textures, no audio, no translations from *Project P.I.T.T.*) and **ZERO `Lossless.dll`**.
- You **must legally own *Project P.I.T.T.* on Steam** and import your own `.zip` or `.rar` archive of the Steam game folder on first launch.
- To enable **Lossless Scaling Frame Generation (LSFG 3.1)**, you **must legally own *Lossless Scaling* on Steam** and supply your own `Lossless.dll` in the in-game settings.
- This is an unofficial community fan port by **Wazakael**, not affiliated with the original developers.

### âœ¨ Key Features
- **100% Native Android ARM64 Vulkan Engine**: Runs directly on a custom-compiled Godot `4.7.2-stable` Forward+ Vulkan runtime â€” no PC emulator, no Wine/Box64 overhead.
- **Standalone Lossless Scaling Frame Generation (LSFG 3.1 â€” x2 / x3 / x4) WITHOUT ADB or Root**:
  - Custom `volk.c` Vulkan loader patch directly chains `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) inside Godot's Vulkan initialization.
  - Import your own `Lossless.dll` directly from Android's file picker in **Settings â†’ PostProcess â†’ Frame Generation (LSFG)**.
  - 1-click **Restart Now** button after changing LSFG mode + safe swapchain drain on Home/Resume.
- **Advanced Mobile Upscaling Suite (All on One Page)**:
  - **Qualcomm Snapdragon GSR v1** (spatial 1-pass shader optimized for Adreno)
  - **Qualcomm Snapdragon GSR v2** (temporal 2-pass Vulkan compute shader with Halton jitter & depth-reconstructed motion vectors)
  - **AMD FSR 1.0** & **AMD FSR 2.2**
  - Quality presets (*Ultra Quality* â†’ *Ultra Performance* + *Custom* slider `33%â€“100%`) with automatic hiding of incompatible options.
- **Custom FPS Limit (`20â€“144 FPS`)**: Dial in your exact native base FPS for LSFG (e.g., `60 â†’ 120 FPS` with `x2`, `40 â†’ 120 FPS` with `x3`, `45 â†’ 90 FPS` with `x2`).
- **Low-End Friendly "Potato (CPU)" Mode**: Reduces physics tick rate (`30 Hz`) and increases mesh LOD aggressiveness for entry-level devices.
- **True 20:9 / Edge-to-Edge Fullscreen**: Toggle **"Fill Screen"** live without restarting (`expand` vs `keep`).
- **Custom Retro Touch Controls + Auto-Switch Gamepad**:
  - Styled to match the game's retro yellow/dark-grey industrial aesthetic.
  - Left virtual stick + right-half camera look, tap to grab, double-tap to throw, hold-and-drag Sprint, contextual `ROT` / `RESET` / `DIST` (vertical drag distance) & unlock-gated buttons (`JUMP`, `SPRINT`, `DUCK`), plus a dedicated `X BACK` button inside the Upgrade Terminal.
  - Automatically hides when you press any USB-C / Bluetooth gamepad button and reappears when you touch the screen.
- **Interactive Performance HUD**: Shows real-time **FPS** (with native + generated breakdown for LSFG), **CPU temp / thermal load**, and **Battery % & Â°C**. Drag anywhere on screen (edge-clamped) and short-tap to toggle **Inline â†” Compact** layout.
- **Local Wi-Fi (LAN) Multiplayer**: Play co-op on the same Wi-Fi network without Steamworks.
- **Full 10-Language Support**: English, FranÃ§ais, EspaÃ±ol, Deutsch, PortuguÃªs (BR), Polski, Ð ÑƒÑÑÐºÐ¸Ð¹, ä¸­æ–‡, æ—¥æœ¬èªž, í•œêµ­ì–´.

### ðŸ“± Requirements
- **Android 10+** (ARM64 / `arm64-v8a` only)
- **Vulkan 1.1+ GPU** (Snapdragon Adreno recommended for LSFG 3.1 & SGSR; works on Mali/Xclipse too)
- A legal Steam copy of **Project P.I.T.T.** zipped into a `.zip` or `.rar` file
- *(Optional)* A legal Steam copy of **Lossless Scaling** (`Lossless.dll`) for LSFG 3.1 Frame Generation

### ðŸš€ Installation Guide
1. Download **`PITT_NATIVE_v1.0.0.apk`** from the [Releases](../../releases) tab and install it.
   > *Note: Google Play Protect may ask to scan the APK since it is sideloaded outside the Play Store. You can verify the SHA-256 checksum in the Release notes.*
2. Compress your Steam `Project P.I.T.T` folder (containing `projectpitt.pck`) into a `.zip` or `.rar` archive and copy it to your phone.
3. Launch **P.I.T.T NATIVE**, pick your language, and tap **"Load Game Data (.zip / .rar)"**.
4. Once extracted, you can optionally delete the source archive â€” future APK updates will keep your game data, saves, settings, and `Lossless.dll` intact!
5. *(Optional â€” LSFG 3.1)* Copy `Lossless.dll` from your Steam *Lossless Scaling* folder to your phone, go to **Settings â†’ PostProcess â†’ Frame Generation (LSFG)**, tap **"Choose file (.dll)"**, select **`x2` / `x3` / `x4`**, and tap **"Restart Now"**.

---

## ðŸ‡«ðŸ‡· FranÃ§ais

### âš ï¸ Avertissement LÃ©gal
- **P.I.T.T NATIVE ne contient AUCUNE ressource propriÃ©taire du jeu** (aucune scÃ¨ne 3D, texture, musique/son ou traduction de *Project P.I.T.T.*) et **AUCUN `Lossless.dll`**.
- Vous **devez possÃ©der lÃ©galement *Project P.I.T.T.* sur Steam** et importer votre propre archive `.zip` ou `.rar` du dossier Steam au premier lancement.
- Pour activer **Lossless Scaling Frame Generation (LSFG 3.1)**, vous **devez possÃ©der lÃ©galement *Lossless Scaling* sur Steam** et fournir votre propre `Lossless.dll` dans les paramÃ¨tres.
- Portage communautaire non officiel crÃ©Ã© par **Wazakael**.

### âœ¨ FonctionnalitÃ©s Principales
- **Moteur Android ARM64 Vulkan 100 % natif** : Godot `4.7.2-stable` Forward+ recompilÃ© sur mesure â€” aucun Ã©mulateur PC ni Wine/Box64.
- **Lossless Scaling Frame Generation (`LSFG 3.1` â€” `x2 / x3 / x4`) autonome SANS ADB ni Root** :
  - Patch C++ `volk.c` qui chaÃ®ne directement la couche Vulkan `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) dans Godot.
  - Import de votre propre `Lossless.dll` via le sÃ©lecteur Android dans **ParamÃ¨tres â†’ PostProcess â†’ Frame Generation (LSFG)**.
  - Bouton **Â« RedÃ©marrer maintenant Â»** en 1 clic + drainage Vulkan sÃ©curisÃ© au retour bureau.
- **Suite complÃ¨te d'Upscaling sur une seule page** : **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporel)**, **FSR 1.0**, **FSR 2.2**, paliers de qualitÃ© + slider `33 % â€“ 100 %`.
- **Limite de FPS personnalisÃ©e (`20 â€“ 144 FPS`)** : rÃ©glez exactement vos FPS natifs de base avant multiplication LSFG (ex. `60 â†’ 120 FPS` en `x2`, `40 â†’ 120 FPS` en `x3`).
- **Mode Â« Potato (CPU) Â»** : optimisÃ© pour les tÃ©lÃ©phones d'entrÃ©e de gamme (`30 Hz` physique + LOD agressif).
- **Plein Ã©cran 20:9 / Edge-to-Edge** : option **Â« Remplir l'Ã©cran Â»** appliquÃ©e en direct sans redÃ©marrage.
- **ContrÃ´les tactiles rÃ©tro + Manette (bascule automatique)** :
  - Interface jaune/gris industriel fidÃ¨le au jeu, camÃ©ra sur la moitiÃ© droite, tap = prendre, double-tap = lancer, sprint maintenu + rotation camÃ©ra, boutons contextuels (`ROT`, `RESET`, `DIST`) et boutons dÃ©bloquÃ©s au fil de la progression (`SAUT`, `SPRINT`, `BAS`), + bouton `X RETOUR` dans le terminal d'amÃ©lioration.
  - DisparaÃ®t automatiquement dÃ¨s qu'on appuie sur une manette USB-C / Bluetooth et rÃ©apparaÃ®t au toucher.
- **HUD de performance interactif** : FPS en direct (natifs + gÃ©nÃ©rÃ©s LSFG), tempÃ©rature CPU et batterie (`%` + `Â°C`). DÃ©plaÃ§able librement au doigt (bloquÃ© sur les bords) et appui court pour basculer **En ligne â†” Compact**.
- **Multijoueur local Wi-Fi (LAN)** : jouez en coop sur le mÃªme rÃ©seau Wi-Fi sans Steamworks.
- **10 langues intÃ©grales** : FranÃ§ais, English, EspaÃ±ol, Deutsch, PortuguÃªs, Polski, Ð ÑƒÑÑÐºÐ¸Ð¹, ä¸­æ–‡, æ—¥æœ¬èªž, í•œêµ­ì–´.

### ðŸš€ Installation
1. TÃ©lÃ©chargez et installez **`PITT_NATIVE_v1.0.0.apk`** depuis l'onglet [Releases](../../releases).
2. Compressez votre dossier Steam `Project P.I.T.T` (contenant `projectpitt.pck`) en `.zip` ou `.rar` et copiez-le sur votre tÃ©lÃ©phone.
3. Lancez **P.I.T.T NATIVE**, choisissez votre langue et appuyez sur **Â« Charger les donnÃ©es du jeu (.zip / .rar) Â»**.
4. Une fois extrait, vous pouvez supprimer l'archive d'origine â€” les futures mises Ã  jour conserveront vos donnÃ©es, sauvegardes, rÃ©glages et `Lossless.dll`.
5. *(Optionnel â€” LSFG 3.1)* Copiez `Lossless.dll` (Steam) sur votre tÃ©lÃ©phone â†’ **ParamÃ¨tres â†’ PostProcess â†’ Frame Generation (LSFG)** â†’ **Â« Choisir le fichier (.dll) Â»** â†’ sÃ©lectionnez **`x2` / `x3` / `x4`** â†’ **Â« RedÃ©marrer maintenant Â»**.

---

## ðŸ‡ªðŸ‡¸ EspaÃ±ol

### âš ï¸ Aviso Legal
- **P.I.T.T NATIVE NO incluye ningÃºn recurso propietario del juego** (sin escenas 3D, texturas, audio ni traducciones de *Project P.I.T.T.*) ni **`Lossless.dll`**.
- Debes **poseer legalmente *Project P.I.T.T.* en Steam** e importar tu propio archivo `.zip` o `.rar` de la carpeta del juego en el primer inicio.
- Para activar **Lossless Scaling Frame Generation (LSFG 3.1)**, debes **poseer legalmente *Lossless Scaling* en Steam** y seleccionar tu propio `Lossless.dll` en los ajustes.
- Port comunitario no oficial creado por **Wazakael**.

### âœ¨ CaracterÃ­sticas Principales
- **Motor Nativo Android ARM64 Vulkan**: Godot `4.7.2-stable` Forward+ compilado a medida, sin emuladores de PC ni Wine/Box64.
- **Lossless Scaling Frame Generation (`LSFG 3.1` â€” `x2 / x3 / x4`) autÃ³nomo SIN ADB ni Root**:
  - Parche C++ en `volk.c` que encadena directamente la capa Vulkan `libVkLayer_LS_frame_generation.so` (`lsfg-vk`).
  - ImportaciÃ³n de tu propio `Lossless.dll` desde el selector de archivos de Android en **Ajustes â†’ PostProcess â†’ Frame Generation (LSFG)** + botÃ³n **Â« Reiniciar ahora Â»** en 1 toque.
- **Upscaling mÃ³vil unificado**: **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporal)**, **FSR 1.0**, **FSR 2.2** y deslizador de escala `33% â€“ 100%`.
- **LÃ­mite de FPS personalizado (`20 â€“ 144 FPS`)**: configura exactamente tus FPS base antes de multiplicar con LSFG (ej. `60 â†’ 120 FPS` con `x2`, `40 â†’ 120 FPS` con `x3`).
- **Modo Â« Potato (CPU) Â»**: pensado para telÃ©fonos de gama baja (`30 Hz` de fÃ­sica + LOD agresivo).
- **Pantalla completa 20:9 / Edge-to-Edge**: opciÃ³n **Â« Fill Screen Â»** en tiempo real sin reiniciar.
- **Controles tÃ¡ctiles retro + Mando automÃ¡tico**: diseÃ±o industrial retro, cÃ¡mara en la mitad derecha, toque = agarrar, doble toque = lanzar, botones contextuales y cambio automÃ¡tico entre mando USB-C/Bluetooth y pantalla tÃ¡ctil.
- **HUD de rendimiento interactivo**: FPS en vivo (nativos + generados), temperatura de CPU y baterÃ­a. Arrastrable con el dedo y toque corto para alternar **En lÃ­nea â†” Compacto**.
- **Multijugador local Wi-Fi (LAN)** y soporte completo para **10 idiomas**.

### ðŸš€ InstalaciÃ³n
1. Descarga e instala **`PITT_NATIVE_v1.0.0.apk`** desde [Releases](../../releases).
2. Comprime tu carpeta de Steam `Project P.I.T.T` (con `projectpitt.pck`) en `.zip` o `.rar` y pÃ¡sala al telÃ©fono.
3. Abre **P.I.T.T NATIVE**, elige tu idioma y pulsa **Â« Cargar datos del juego (.zip / .rar) Â»**.
4. *(Opcional â€” LSFG 3.1)* Copia tu `Lossless.dll` de Steam al telÃ©fono â†’ **Ajustes â†’ PostProcess â†’ Frame Generation (LSFG)** â†’ **Â« Elegir archivo (.dll) Â»** â†’ elige **`x2` / `x3` / `x4`** â†’ **Â« Reiniciar ahora Â»**.

---

## ðŸ› ï¸ Building the Custom Godot 4.7.2 LSFG Runtime from Source
```bash
git clone --depth 1 --branch 4.7.2-stable https://github.com/godotengine/godot.git
cd godot
git apply /path/to/patches/godot_4.7.2_lsfg_volk.patch
python misc/scripts/install_swappy_android.py
scons platform=android arch=arm64 target=template_release swappy=yes use_volk=yes production=yes debug_symbols=no -j16
```

## â¤ï¸ Credits
- **Android Port, Launcher, SGSR v1/v2 Shaders, Touch UI, LAN & Zero-ADB LSFG Integration**: **Wazakael**
- **Original Game**: *Project P.I.T.T.* developers
- **Vulkan Frame Generation Layer**: `lsfg-vk` / `lsfg-vk-android`
- **Archive Extraction**: `7-Zip-JBinding-4Android`
