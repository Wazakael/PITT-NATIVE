<p align="center">
  <img src="launcher/pitt_native_icon.png" alt="P.I.T.T NATIVE Logo" width="160" />
</p>

<h1 align="center">P.I.T.T NATIVE</h1>

<p align="center">
  <b>Unofficial 100% Native Android (ARM64 Vulkan &amp; OpenGL ES 3) Port &amp; Zero-Asset Launcher for <i>Project P.I.T.T.</i></b><br/>
  Featuring Standalone <b>Lossless Scaling LSFG 3.1</b> (Zero ADB / Zero Root), <b>Qualcomm SGSR v1 &amp; v2</b>, <b>FSR 1.0 / 2.2</b>, <b>Online Co-op (EOS + Live Voice Chat)</b> &amp; Wi-Fi LAN, <b>Top 50 Global Leaderboard &amp; 23/23 Achievements</b>, <b>3D Industrial Radio with Co-op P2P Music Sharing</b>, Retro Touch Controls, Haptics, HUD Themes &amp; Instant In-App `.pck` OTA Updates.<br/><br/>
  <a href="#-english"><img src="https://flagcdn.com/20x15/gb.png" width="18" alt="EN" /> English</a> •
  <a href="#-fran%C3%A7ais"><img src="https://flagcdn.com/20x15/fr.png" width="18" alt="FR" /> Français</a> •
  <a href="#-espa%C3%B1ol"><img src="https://flagcdn.com/20x15/es.png" width="18" alt="ES" /> Español</a> •
  <a href="#-faq--quick-tips">❓ FAQ</a>
</p>

<p align="center">
  <a href="https://github.com/Wazakael/PITT-NATIVE/releases/latest"><img src="https://img.shields.io/github/v/release/Wazakael/PITT-NATIVE?label=Latest%20Release&color=blue" /></a>
  <a href="https://github.com/Wazakael/PITT-NATIVE/releases"><img src="https://img.shields.io/github/downloads/Wazakael/PITT-NATIVE/total?label=Downloads&color=brightgreen" /></a>
  <img src="https://img.shields.io/badge/Platform-Android%20ARM64-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/Playability-~99%25%20Playable-2ECC71" />
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2%20Vulkan-478CBF?logo=godotengine&logoColor=white" />
  <img src="https://img.shields.io/badge/Frame%20Gen-LSFG%203.1%20(No%20ADB)-F7BA14" />
  <a href="https://youtu.be/qTW1iAPc_xo"><img src="https://img.shields.io/badge/YouTube-Watch%20Trailer-FF0000?logo=youtube&logoColor=white" /></a>
</p>

<p align="center">
  <a href="https://github.com/Wazakael/PITT-NATIVE/releases/latest">
    <img src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F%20Download%20Latest%20APK-v1.8.11%20(ARM64)-F7BA14?style=for-the-badge" alt="Download Latest APK" />
  </a>
</p>

<p align="center">
  <a href="https://youtu.be/qTW1iAPc_xo">
    <img src="https://img.youtube.com/vi/qTW1iAPc_xo/maxresdefault.jpg" alt="Watch P.I.T.T NATIVE Android Gameplay Trailer on YouTube" width="760" />
  </a><br/>
  <sub>▶️ <a href="https://youtu.be/qTW1iAPc_xo"><b>Watch the Official 1080p60 Android Gameplay Trailer on YouTube</b></a></sub>
</p>

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### ⚠️ Legal Notice / Disclaimer
- **P.I.T.T NATIVE contains ZERO copyrighted game assets** (no 3D scenes, no textures, no audio, no translations from *Project P.I.T.T.*) and **ZERO `Lossless.dll`**.
- You **must legally own *Project P.I.T.T.* on Steam** and import your own `.zip` or `.rar` archive of the Steam game folder on first launch.
- To enable **Lossless Scaling Frame Generation (LSFG 3.1)**, you **must legally own *Lossless Scaling* on Steam** and supply your own `Lossless.dll` in the in-game settings.
- This is an unofficial community fan port by **Wazakael**, not affiliated with the original developers.

### ✅ Playability & Compatibility Status (~99% Playable)
| Mode / Feature | Status | Details |
|---|---|---|
| **Full Campaign (Phases 1 → 5)** | **100%** | Completable from start to finish (Main Ending + Secret Ending + Credits) |
| **Bluetooth / USB-C Controller** | **~99%** | Full native gamepad support with synchronized Rumble for all actions, menus & Sandbox |
| **100% Touch Controls** | **~99%** | All actions mapped contextually (Grab, Throw, Equip, Flashlight/UV, Snap Grid, Auto-Rack via `USE`, Sandbox) |
| **Native Achievements & Top 50** | **100%** | All **23/23 game achievements** unlocked & saved locally with golden toast banners + **Global EOS Top 50 Leaderboard** (unlimited BigInt scores) |
| **Online Co-op (EOS + Voice) & LAN** | **100%** | Up to 4 players, room codes, password lock, live RTC voice chat with auto music ducking & local Wi-Fi LAN |
| **Steam-Only Cloud/Friends (~1%)** | **Replaced** | Steam Cloud & Steam Friends invites are PC-only (replaced by 1-Click Local Backup/Restore & EOS Online Lobbies) |

### ✨ Key Features
- 📱 **100% Native Android ARM64 Vulkan Engine**: Runs directly on a custom-compiled Godot `4.7.2-stable` Forward+ Vulkan runtime — no PC emulator, no Wine/Box64 overhead.
- 🚀 **Standalone Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) WITHOUT ADB or Root**:
  - Custom `volk.c` Vulkan loader patch chains `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) directly inside Godot's Vulkan initialization.
  - Import your own `Lossless.dll` from Android's file picker in **Settings → PostProcess → Frame Generation (LSFG)** + **LSFG Flow Scale (`50%–100%`)** to lower GPU thermals + 1-click **Restart Now**.
- 🎨 **Advanced Mobile Upscaling Suite (All on One Page)**:
  - **Qualcomm Snapdragon GSR v1** (spatial 1-pass shader optimized for Adreno)
  - **Qualcomm Snapdragon GSR v2** (temporal 2-pass Vulkan compute shader with Halton jitter & depth-reconstructed motion vectors)
  - **AMD FSR 1.0** & **AMD FSR 2.2**
  - 1-click **Quick Graphics Profiles** (*Potato*, *Battery 60 FPS*, *Balanced SGSR v2*, *Ultra 120 FPS*) + **Reset Graphics Defaults** + Adaptive GPU tier shader warm-up.
- 🎯 **Dynamic Refresh-Rate-Aware FPS Limit + Custom Slider (`20–144+ FPS`)**:
  - Automatically detects your display refresh rate (`60 / 90 / 120 / 144 Hz`) and proposes exact tear-free integer divisors (e.g. `36 / 48 / 72 / 144` on 144 Hz, `30 / 40 / 60 / 120` on 120 Hz) plus a **Custom** slider with live `Base → LSFG` preview.
- 🎮 **Full Retro Touch Controls, Sandbox Mode & Gamepad Auto-Switch**:
  - **Touch Layout Editor**: Drag every button freely, resize individually (`60%–160%`), adjust global opacity (`30%–100%`), toggle button labels (icon-only mode), haptics, dedicated **Touch Sensitivity** & **Touch Invert Y** (strictly decoupled from Gamepad controls).
  - **Full Touch Sandbox & Android Back**: Dedicated **`SANDBOX`** touch button in Sandbox Mode, multilingual **`X BACK`** button on all overlays (Upgrade Terminal & Sandbox Panel), and native **Android Back gesture/button** support (without quitting the app).
  - Automatically hides when you press any USB-C / Bluetooth gamepad button and reappears on screen touch.
- 📊 **Interactive Performance HUD**:
  - Live **FPS** (with native + LSFG generated breakdown), **CPU temp / thermal load**, **Battery % & °C**, **LAN Ping**, and **RAM + VRAM**.
  - **Drag** anywhere on screen (or use Quick Position presets to avoid camera punch-holes), **single-tap** to toggle **Horizontal ↔ Compact**, and **double-tap** to toggle **RAM + VRAM** telemetry!
- 🌐 **Free Online Co-op (EOS + Live Voice Chat) & Drop-In Wi-Fi LAN (4 Players Max)**:
  - Play online over 4G/5G/Wi-Fi with **zero VPN and no Epic account** (anonymous Device ID), **6-character room codes**, **optional password protection (padlock)**, **high-quality RTC voice chat** (Push-to-Talk / Continuous + tactile mic button), **multilingual profanity filter**, and **Host Kick / Persistent Block List** — or switch anytime to local **Drop-In Wi-Fi LAN**.
- 📻 **3D Industrial Radio ($100 at Upgrade Terminal) with Full Co-op P2P Music Sharing**:
  - Custom retro PSX 360° boombox (rubber bumpers, hazard stripes, spinning cassette reels, directional 3D speaker cone, floating 3D track title, Shuffle / Loop / Delete) that drops from the tube and plays your own `.mp3` / `.ogg` / `.wav` files — automatically sharing the full playlist and downloading missing songs in the background over **EOS Online & LAN Co-op**!
- 📳 **Android Haptics, 4 HUD/Terminal Themes & ×5 Quick-Buy**: Fine tactile vibrations, 4 live HUD color themes (*P.I.T.T. Yellow*, *CRT Green*, *Industrial Cyan*, *Alert Red*), and fast `x5` buying in the Upgrade Terminal.
- 🛡️ **Fair Co-op Leaderboard & Anti-Cheat Protection**: Guests personally earn points for products they throw/push/sweep into the pit, and device-bound save signatures prevent PC or shared saves from hijacking the Top 50 Leaderboard.
- ⚡ **Direct In-App OTA Auto-Updater (`.pck` & `.apk`), Unified Downloads Folder & Crash Watchdog**:
  - Automatic `.pck` hot-patching (zero Android install prompt) + fallback `.apk` OTA with auto-relaunch (`ACTION_MY_PACKAGE_REPLACED`).
  - Clean **`Download/P.I.T.T NATIVE/`** folder (`Backups/`, `Music/`, `Crash_Reports/`) + **OpenGL ES 3 Fast Mode** fallback for Mali/MediaTek GPUs + automatic Freeze & Crash Watchdog.
- 🌍 **Full 100% 10-Language Support** (with universal multilingual font fallback): <img src="https://flagcdn.com/16x12/gb.png" width="16" alt="EN" /> English, <img src="https://flagcdn.com/16x12/fr.png" width="16" alt="FR" /> Français, <img src="https://flagcdn.com/16x12/es.png" width="16" alt="ES" /> Español, <img src="https://flagcdn.com/16x12/de.png" width="16" alt="DE" /> Deutsch, <img src="https://flagcdn.com/16x12/br.png" width="16" alt="PT-BR" /> Português (BR), <img src="https://flagcdn.com/16x12/pl.png" width="16" alt="PL" /> Polski, <img src="https://flagcdn.com/16x12/ru.png" width="16" alt="RU" /> Русский, <img src="https://flagcdn.com/16x12/cn.png" width="16" alt="CN" /> 中文, <img src="https://flagcdn.com/16x12/jp.png" width="16" alt="JP" /> 日本語, <img src="https://flagcdn.com/16x12/kr.png" width="16" alt="KR" /> 한국어.

### 📱 Requirements
- **Android 10+** (ARM64 / `arm64-v8a` only)
- **Vulkan 1.1+ GPU** (Snapdragon Adreno recommended for LSFG 3.1 & SGSR; works on Mali/Xclipse too)
- A legal Steam copy of **Project P.I.T.T.** compressed into a `.zip` or `.rar` file
- *(Optional)* A legal Steam copy of **Lossless Scaling** (`Lossless.dll`) for LSFG 3.1 Frame Generation

### 🚀 Installation Guide
1. Download the latest **`PITT_NATIVE_v1.7.2.apk`** from the [Releases](../../releases/latest) tab and install it.
2. Compress your Steam `Project P.I.T.T` folder (containing `projectpitt.pck`) into a `.zip` or `.rar` archive and copy it to your phone.
3. Launch **P.I.T.T NATIVE**, pick your language, and tap **"Load Game Data (.zip / .rar)"**.
4. Once extracted, you can delete the source archive — future **in-app OTA updates** keep your game data, saves, settings, and `Lossless.dll` intact!
5. *(Optional — LSFG 3.1)* Copy `Lossless.dll` from your Steam *Lossless Scaling* folder to your phone, go to **Settings → PostProcess → Frame Generation (LSFG)**, tap **"Choose file (.dll)"**, select **`x2` / `x3` / `x4`**, and tap **"Restart Now"**.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### ⚠️ Avertissement Légal
- **P.I.T.T NATIVE ne contient AUCUNE ressource propriétaire du jeu** (aucune scène 3D, texture, musique/son ou traduction de *Project P.I.T.T.*) et **AUCUN `Lossless.dll`**.
- Vous **devez posséder légalement *Project P.I.T.T.* sur Steam** et importer votre propre archive `.zip` ou `.rar` du dossier Steam au premier lancement.
- Pour activer **Lossless Scaling Frame Generation (LSFG 3.1)**, vous **devez posséder légalement *Lossless Scaling* sur Steam** et fournir votre propre `Lossless.dll` dans les paramètres.
- Portage communautaire non officiel créé par **Wazakael**.

### ✅ État de Jouabilité & Compatibilité (~99 % Jouable)
| Mode / Fonctionnalité | Statut | Détails |
|---|---|---|
| **Campagne Complète (Phases 1 → 5)** | **100 %** | Terminable de A à Z (Fin principale + Fin secrète + Crédits) |
| **Manette Bluetooth / USB-C** | **~99 %** | Prise en charge complète avec vibrations synchronisées pour toutes les actions, menus et Sandbox |
| **100 % Tactile** | **~99 %** | Toutes les actions contextuelles intégrées (Saisir, Jeter, Équiper, Lampe/UV, Snap Grid, Auto-Rack via `USE`, Sandbox) |
| **Succès Natifs & Top 50 Global** | **100 %** | Les **23/23 succès du jeu** déblocables et sauvegardés en local avec bannière dorée animée + **Classement Top 50 Global EOS** (scores illimités BigInt) |
| **Co-op En Ligne (EOS + Vocal) & LAN** | **100 %** | Jusqu'à 4 joueurs, codes de salle, mot de passe, chat vocal RTC avec baisse auto musique et Wi-Fi LAN |
| **Steam Cloud / Amis (~1 %)** | **Remplacé** | Steam Cloud et invitations Steam réservés au PC (remplacés par Export/Restauration 1 clic & Lobbies en ligne EOS) |

### ✨ Fonctionnalités Principales
- 📱 **Moteur Android ARM64 Vulkan 100 % natif** : Godot `4.7.2-stable` Forward+ recompilé sur mesure — aucun émulateur PC ni Wine/Box64.
- 🚀 **Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) autonome SANS ADB ni Root** :
  - Patch C++ `volk.c` qui chaîne directement `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) dans Godot + **LSFG Flow Scale (`50 % – 100 %`)** pour réduire la chauffe GPU + bouton **« Redémarrer maintenant »** en 1 clic.
- 🎨 **Suite d'Upscaling sur une seule page** : **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporel)**, **FSR 1.0**, **FSR 2.2**, **Profils rapides** (*Potato*, *Batterie 60 FPS*, *Équilibré SGSR v2*, *Ultra 120 FPS*) et bouton **Réinitialiser graphismes**.
- 🎯 **Limite de FPS dynamique selon les Hz de l'écran + Curseur personnalisé (`20 – 144+ FPS`)** : propose automatiquement les diviseurs exacts de votre écran (`60 / 90 / 120 / 144 Hz`) + barre libre avec aperçu `Base → LSFG`.
- 🎮 **Contrôles tactiles rétro complets, Mode Sandbox & Manette (bascule auto)** :
  - **Éditeur tactile** (position, taille `60 % – 160 %`, opacité `30 % – 100 %`), **Sensibilité & Axe Y tactile** indépendants de la manette, vibrations, mode **icônes seules (texte ON/OFF)**.
  - **Mode Sandbox 100 % tactile** (bouton `SANDBOX` + `X RETOUR` dans les 10 langues sur tous les overlays) et **geste / bouton Retour natif Android** (sans quitter le jeu).
- 📊 **HUD Performances interactif** : FPS (natifs + générés LSFG), température CPU, batterie (`%` + `°C`), Ping LAN et **RAM + VRAM**. **Glisser** pour déplacer (ou positions rapides anti-poinçon), **1 clic** pour **Horizontal ↔ Compact**, **double-clic** pour afficher/masquer **RAM + VRAM**.
- 🌐 **Co-op En Ligne gratuit (EOS + Chat Vocal) & Wi-Fi LAN Drop-In (4 joueurs max)** :
  - Jouez en ligne en 4G/5G/Wi-Fi **sans VPN et sans compte Epic** (Device ID anonyme), **code de salle 6 car.**, **mot de passe optionnel (cadenas)**, **chat vocal RTC haute qualité** (Push-to-Talk / Continu + bouton micro tactile), **filtre anti-insultes multilingue**, et **Virer / Bloquer (persistant)** — ou basculez en **Wi-Fi LAN Drop-In** à tout moment.
- ⚡ **Mises à jour OTA automatiques (`.pck` & `.apk`), Export sauvegarde en 1 clic** (`Download/PITT_NATIVE_Backups/`), **Auto-Pause Solo** et **10 langues 100 % intégrales** : <img src="https://flagcdn.com/16x12/fr.png" width="16" alt="FR" /> Français, <img src="https://flagcdn.com/16x12/gb.png" width="16" alt="EN" /> English, <img src="https://flagcdn.com/16x12/es.png" width="16" alt="ES" /> Español, <img src="https://flagcdn.com/16x12/de.png" width="16" alt="DE" /> Deutsch, <img src="https://flagcdn.com/16x12/br.png" width="16" alt="PT-BR" /> Português (BR), <img src="https://flagcdn.com/16x12/pl.png" width="16" alt="PL" /> Polski, <img src="https://flagcdn.com/16x12/ru.png" width="16" alt="RU" /> Русский, <img src="https://flagcdn.com/16x12/cn.png" width="16" alt="CN" /> 中文, <img src="https://flagcdn.com/16x12/jp.png" width="16" alt="JP" /> 日本語, <img src="https://flagcdn.com/16x12/kr.png" width="16" alt="KR" /> 한국어.

### 🚀 Installation
1. Téléchargez et installez **`PITT_NATIVE_v1.5.0.apk`** depuis l'onglet [Releases](../../releases/latest).
2. Compressez votre dossier Steam `Project P.I.T.T` (contenant `projectpitt.pck`) en `.zip` ou `.rar` et copiez-le sur votre téléphone.
3. Lancez **P.I.T.T NATIVE**, choisissez votre langue et appuyez sur **« Charger les données du jeu (.zip / .rar) »**.
4. Une fois extrait, les futures mises à jour **OTA** conserveront automatiquement vos données, sauvegardes, réglages et `Lossless.dll`.
5. *(Optionnel — LSFG 3.1)* Copiez `Lossless.dll` (Steam) sur votre téléphone → **Paramètres → PostProcess → Frame Generation (LSFG)** → **« Choisir le fichier (.dll) »** → sélectionnez **`x2` / `x3` / `x4`** → **« Redémarrer maintenant »**.

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### ⚠️ Aviso Legal
- **P.I.T.T NATIVE NO incluye ningún recurso propietario del juego** ni **`Lossless.dll`**.
- Debes **poseer legalmente *Project P.I.T.T.* en Steam** e importar tu propio archivo `.zip` o `.rar` en el primer inicio (y tu propio `Lossless.dll` de Steam si deseas activar LSFG 3.1).
- Port comunitario no oficial creado por **Wazakael**.

### ✅ Estado de Jugabilidad y Compatibilidad (~99% Jugable)
| Modo / Función | Estado | Detalles |
|---|---|---|
| **Campaña Completa (Fases 1 → 5)** | **100%** | Completable de principio a fin (Final principal + Final secreto + Créditos) |
| **Mando Bluetooth / USB-C** | **~99%** | Soporte nativo completo con vibración sincronizada para todas las acciones, menús y Sandbox |
| **100% Táctil** | **~99%** | Todas las acciones contextuales (Agarrar, Lanzar, Equipar, Linterna/UV, Snap Grid, Auto-Rack con `USE`, Sandbox) |
| **Logros Nativos y Top 50 Global** | **100%** | Los **23/23 logros del juego** desbloqueables en local con banner dorado + **Top 50 Global EOS** (puntuaciones ilimitadas) |
| **Co-op Online (EOS + Voz) y LAN** | **100%** | Hasta 4 jugadores, códigos de sala, contraseña, chat de voz RTC con atenuación de música y Wi-Fi LAN |
| **Steam Cloud / Amigos (~1%)** | **Sustituido** | Steam Cloud e invitaciones de Steam son solo de PC (sustituidos por Copia Local en 1 clic y Lobbies Online EOS) |

### ✨ Características Principales
- 📱 **Motor Nativo Android ARM64 Vulkan** (`Godot 4.7.2-stable`) sin emuladores ni Wine/Box64.
- 🚀 **Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) autónomo SIN ADB ni Root** + **LSFG Flow Scale (`50%–100%`)**.
- 🎨 **Upscaling móvil unificado**: **Qualcomm SGSR v1 / v2**, **FSR 1.0 / 2.2**, **Perfiles gráficos rápidos** y **Límite de FPS dinámico según los Hz de pantalla** + deslizador personalizado.
- 🎮 **Controles táctiles retro + Modo Sandbox + Mando automático**: Editor de diseño táctil, sensibilidad e invertir eje Y táctil independientes del mando, botón táctil **`SANDBOX`**, botón **`X VOLVER`** en 10 idiomas y soporte nativo del **gesto Atrás de Android**.
- 📊 **HUD de rendimiento interactivo**: arrastra libremente (o elige posición anti-notch), **1 toque** para **Horizontal ↔ Compacto**, **doble toque** para activar **RAM + VRAM**.
- 🌐 **Co-op Online gratuito (EOS + Chat de voz + Candado) y Wi-Fi LAN Drop-In** (máx. 4 jugadores, sin VPN ni cuenta Epic, filtro multilingüe y moderación Expulsar/Bloquear).
- ⚡ **Actualizador OTA automático (`.pck` / `.apk`)**, **Exportar copia de partida** en 1 toque, **Auto-Pausa en Solitario** y **10 idiomas al 100%** : <img src="https://flagcdn.com/16x12/es.png" width="16" alt="ES" /> Español, <img src="https://flagcdn.com/16x12/gb.png" width="16" alt="EN" /> English, <img src="https://flagcdn.com/16x12/fr.png" width="16" alt="FR" /> Français, <img src="https://flagcdn.com/16x12/de.png" width="16" alt="DE" /> Deutsch, <img src="https://flagcdn.com/16x12/br.png" width="16" alt="PT-BR" /> Português (BR), <img src="https://flagcdn.com/16x12/pl.png" width="16" alt="PL" /> Polski, <img src="https://flagcdn.com/16x12/ru.png" width="16" alt="RU" /> Русский, <img src="https://flagcdn.com/16x12/cn.png" width="16" alt="CN" /> 中文, <img src="https://flagcdn.com/16x12/jp.png" width="16" alt="JP" /> 日本語, <img src="https://flagcdn.com/16x12/kr.png" width="16" alt="KR" /> 한국어.

### 🚀 Instalación
1. Descarga e instala **`PITT_NATIVE_v1.7.2.apk`** desde [Releases](../../releases/latest).
2. Comprime tu carpeta de Steam `Project P.I.T.T` (con `projectpitt.pck`) en `.zip` o `.rar` y pásala al teléfono.
3. Abre **P.I.T.T NATIVE**, elige tu idioma y pulsa **« Cargar datos del juego (.zip / .rar) »**.
4. *(Opcional — LSFG 3.1)* Copia tu `Lossless.dll` de Steam al teléfono → **Ajustes → PostProcess → Frame Generation (LSFG)** → **« Elegir archivo (.dll) »** → elige **`x2` / `x3` / `x4`** → **« Reiniciar ahora »**.

---

## ❓ FAQ & Quick Tips
- **Google Play Protect asks to scan the APK?** Normal for sideloaded APKs signed with an independent developer key. Every release includes its exact **SHA-256** checksum and a **VirusTotal** link (`0 detections`).
- **Best FPS Limit for LSFG 3.1?** Pick an exact divisor of your screen's refresh rate! Example: on a **120 Hz** screen use `60 FPS × 2 = 120` or `40 FPS × 3 = 120`; on a **144 Hz** screen use `72 FPS × 2 = 144` or `48 FPS × 3 = 144`.
- **High GPU temperature with LSFG?** Lower **LSFG Flow Scale** to `65%` or `50%` in **Settings → PostProcess** — it keeps smooth motion while significantly cutting GPU load and heat.
- **Changelogs**: Full release history is archived in [`changelogs/`](changelogs/) and on the [Releases](../../releases) page.

---

## 🌐 Compilation & Multijoueur (EOS)

Pour respecter strictement les règles GitHub et la licence du **SDK Epic Online Services (EOS)**, **aucun binaire propriétaire du SDK EOS** ni **aucun identifiant privé** (`eos_config.json`) n'est inclus dans ce dépôt. Le mode **LAN (Wi-Fi local)** fonctionne immédiatement sans rien installer ; pour compiler ou tester le mode **En ligne (EOS + Chat Vocal)** :

1. **Télécharger le SDK EOS / plugin EOSG (gratuit)** :
   - Créez un produit gratuit sur l'[Epic Developer Portal](https://dev.epicgames.com/portal/) (policy *Peer2Peer* avec *Lobbies* + *Voice* activés).
   - Téléchargez le plugin **Epic Online Services for Godot (`EOSG 3.1.0+`)** (avec les bibliothèques Android `arm64-v8a` et/ou Windows du SDK EOS) et placez le dossier extrait dans :
     ```text
     addons/epic-online-services-godot/
     ```
   - *(Ce dossier est automatiquement exclu par `.gitignore` afin de ne jamais redistribuer les binaires EOS sur Git.)*

2. **Configurer vos propres identifiants EOS locaux** :
   - Dupliquez le fichier modèle [`eos_config.example.json`](eos_config.example.json) à la racine du projet Godot et renommez la copie en **`eos_config.json`**.
   - Remplissez vos propres clés de test (`product_id`, `sandbox_id`, `deployment_id`, `client_id`, `client_secret`, `encryption_key`) issues de votre Epic Developer Portal.
   - Dans vos paramètres d'export Android (`export_presets.cfg`, également ignoré par Git), renseignez votre `epic_online_services/client_id` et incluez `eos_config.json` dans `include_filter`.
   - **Ne commitez JAMAIS `eos_config.json` ni `export_presets.cfg`** — consultez [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md) avant tout `git push` ou publication de release.

> *(EN)* **Building Online Co-op (EOS)**: EOS SDK binaries (`addons/epic-online-services-godot/`) and live credentials (`eos_config.json`) are intentionally excluded from this repository. Local Wi-Fi LAN works out of the box. To build Online Co-op, install **EOSG 3.1.0+** from the Epic Developer Portal into `addons/epic-online-services-godot/` and copy `eos_config.example.json` to `eos_config.json` with your own test credentials. Always review [`RELEASE_CHECKLIST.md`](RELEASE_CHECKLIST.md) before pushing.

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
- **GDScript** — Android launcher, 10-language UI, retro touch controls & layout editor, interactive performance HUD, SGSR v2 compositor, Drop-In LAN multiplayer, in-app OTA updater & Steamworks offline stubs
- **Java (Android SDK / SAF)** — `GodotApp.java` & `PittOtaFileProvider.java` (`.zip`/`.rar` `7-Zip-JBinding` & `Lossless.dll` SAF importer, in-app OTA installer, hardware telemetry, high refresh rate & 1-click LSFG restart)
- **C / Vulkan (`volk.c`)** — Custom Godot `4.7.2-stable` Vulkan loader patch chaining `libVkLayer_LS_frame_generation.so` (`LSFG 3.1`) directly without ADB or Root + safe `waitIdle()` swapchain drain
- **GLSL / Godot Shading Language** — Qualcomm Snapdragon GSR v1 (spatial) & GSR v2 (temporal 2-pass Vulkan compute shaders)

## 👥 Contributors
- **[@Wazakael](https://github.com/Wazakael)** — Creator & Lead Maintainer (Android ARM64 port, Zero-ADB LSFG 3.1 integration, Qualcomm SGSR v1/v2, retro touch controls, Drop-In LAN co-op, OTA updater & launcher)

## ❤️ Credits & Transparency
- **Android Port, Launcher, SGSR v1/v2 Shaders, Touch UI, LAN & Zero-ADB LSFG Integration**: **Wazakael**
- **AI Development Assistance**: Developed with assistance from **Google Gemini** & **Antigravity** (Vulkan `volk.c` layer patch, SGSR shader porting, Android SAF launcher & GDScript optimizations)
- **Original Game**: *Project P.I.T.T.* developers
- **Vulkan Frame Generation Layer**: `lsfg-vk` / `lsfg-vk-android`
- **Archive Extraction**: `7-Zip-JBinding-4Android`
