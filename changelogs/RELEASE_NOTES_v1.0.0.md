> **SHA-256 (`PITT_NATIVE_v1.0.0.apk`)**: `11EA8B6D29437CF49E3A00E4890466CF85C0CA3B975F364AD0AECB7F0CB33D05`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/11ea8b6d29437cf49e3a00e4890466cf85c0ca3b975f364ad0aecb7f0cb33d05  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Contains ZERO copyrighted game assets & ZERO `Lossless.dll`** — requires your own legal Steam files.

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's Changed vs. the Original PC Game (Full Changelog)

### Engine & Performance
- 📱 **Native Android ARM64 Vulkan Build**: Custom-compiled Godot `4.7.2-stable` (`template_release`) with Swappy Frame Pacing and `VSYNC_MAILBOX` + highest display refresh rate negotiation (90 / 120 / 144 / 165 Hz).
- 🚀 **Standalone Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) without ADB or Root**:
  - Direct Khronos Vulkan Layer chaining in `volk.c` (`layer_vkGetInstanceProcAddr` / `layer_vkGetDeviceProcAddr` + `VK_LOADER_DATA_CALLBACK`).
  - Safe GPU/present-thread drain (`LSFG_3_1::waitIdle` + `vkDeviceWaitIdle`) before swapchain/surface destruction to prevent crashes on Home/Resume.
  - User-supplied `Lossless.dll` imported via Android SAF picker (validated via PE `MZ` + `DXBC` signature) + 1-click **Restart Now** button.
- 🎨 **Upscaling & Graphics Suite (Unified Page)**:
  - Added **Qualcomm SGSR v1** (spatial Adreno shader), **Qualcomm SGSR v2** (temporal 2-pass Vulkan compute shader), **AMD FSR 1.0**, and **AMD FSR 2.2** with quality presets + `33%–100%` render scale slider.
  - Added **Custom FPS Limit (`20–144 FPS`)** capping native base FPS cleanly for LSFG (`60 → 120`, `40 → 120`, etc.).
  - Added **Mode Potato (CPU)** (`30 Hz` physics, aggressive mesh LOD) for low-end devices.
  - Added **Anisotropic Filtering** (`OFF / 4x / 8x / 16x`), **Retro Resolution** (`360p / 540p / 720p / Native`), and automatic hiding of incompatible options per upscaler.
  - Optimized mobile defaults on first launch (`60 FPS`, `AA OFF`, `Low`, `Retro ON 720p`, `Aniso 16x`, `Auto-Craft ON`, `Menu Scale 70%`).

### Launcher, Storage & Offline Standalone
- 📦 **Zero-Asset Standalone Launcher**: Supports importing both **`.zip`** and **`.rar`** (RAR4 & RAR5 via native ARM64 `7-Zip-JBinding`) of the Steam game folder, with async progress bar, optional source-archive deletion, original procedural launcher music, and full persistence across APK updates.
- 📦 **100% Offline Standalone**: Steamworks calls cleanly stubbed without breaking local saves, unlocks, or progression.
- 🌐 **Local Wi-Fi (LAN) Co-op**: Replaced Steam networking with direct LAN multiplayer.

### Controls, Display & UI
- 🖥️ **20:9 / Edge-to-Edge Fullscreen**: Native display cutout support + live **"Fill Screen"** toggle (`expand` vs `keep`).
- 🎮 **Retro Touch Controls + Auto-Switch Gamepad**:
  - 7-button retro P.I.T.T.-styled touch layout (50/50 movement/camera split, tap = grab, double-tap = throw, hold-drag Sprint, contextual `ROT`/`RESET`/`DIST`, unlock-gated `JUMP`/`SPRINT`/`DUCK`, contextual `USE`, dedicated `X BACK` in Upgrade Terminal).
  - Auto-hides on gamepad input and reappears on screen touch.
- 🎮 **Scrollable Settings Menus**: Vertical touch drag & gamepad right-stick scrolling.
- 🚀 **Interactive Performance HUD**: Draggable (edge-clamped) & tap-to-toggle **Inline ↔ Compact**, displaying real-time FPS (+ LSFG native/generated), CPU temperature/thermal load, and battery `%` / `°C`.
- 🌐 **10-Language Support**: Full translations across launcher, settings, DLL picker, and mounted Steam game translations.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Toutes les modifications par rapport au jeu PC original

### Moteur & Performances
- 📱 **Portage natif Android ARM64 Vulkan** : Godot `4.7.2-stable` (`template_release`) recompilé sur mesure avec Swappy, `VSYNC_MAILBOX` et demande automatique de la fréquence d'écran maximale (90 / 120 / 144 / 165 Hz).
- 🚀 **Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) autonome sans ADB ni Root** :
  - Chaînage direct de la couche Vulkan `lsfg-vk` dans `volk.c` + drainage sécurisé (`LSFG_3_1::waitIdle`) au retour bureau/multitâche.
  - Importation de votre propre `Lossless.dll` via Android SAF + bouton **« Redémarrer maintenant »** en 1 clic.
- 🎨 **Suite Upscaling & Graphismes regroupée sur une seule page** :
  - Ajout de **Qualcomm SGSR v1**, **Qualcomm SGSR v2 (Temporel)**, **AMD FSR 1.0** et **AMD FSR 2.2** avec paliers de qualité + slider `33 % – 100 %`.
  - Ajout d'une **limite de FPS personnalisée (`20 – 144 FPS`)** bridant les FPS natifs de base pour LSFG (`60 → 120`, `40 → 120`, etc.).
  - Ajout du **Mode Potato (CPU)** pour les smartphones d'entrée de gamme, du **Filtrage Anisotrope (`4x/8x/16x`)** et du choix de **Résolution Rétro (`360p / 540p / 720p`)**.

### Lanceur, Stockage & Hors-ligne
- 🌐 **Lanceur sans aucune ressource du jeu** : import `.zip` et `.rar` (RAR4/RAR5), barre de progression asynchrone, proposition de suppression de l'archive, musique originale du lanceur et persistance complète lors des mises à jour.
- 🌐 **100 % hors-ligne** (Steamworks neutralisé sans casser les sauvegardes) + **Multijoueur local Wi-Fi (LAN)**.

### Contrôles, Écran & Interface
- 🖥️ **Plein écran 20:9 / Edge-to-Edge** avec option **« Remplir l'écran »** à chaud.
- 🎮 **Contrôles tactiles rétro + Manette auto-switch** : boutons stylisés aux couleurs du jeu, caméra à droite, tap = prendre, double-tap = lancer, sprint + caméra, boutons contextuels et progressifs, bouton `X RETOUR` dans le terminal d'amélioration.
- 🚀 **Menus défilables** (au doigt + joystick droit) et **HUD de performance interactif** (FPS natifs + LSFG, CPU °C, Batterie % / °C, déplaçable au doigt, appui court En ligne ↔ Compact).
- 🌐 **Support complet des 10 langues**.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Todos los cambios respecto al juego original de PC

- 📱 **Motor nativo Android ARM64 Vulkan** (Godot `4.7.2-stable` Release) con **Lossless Scaling LSFG 3.1 (`x2 / x3 / x4`) autónomo sin ADB ni Root** (importa tu propio `Lossless.dll` + botón **« Reiniciar ahora »** en 1 toque + drenaje seguro al minimizar).
- 🎨 **Upscaling unificado**: **Qualcomm SGSR v1 & v2**, **FSR 1.0 & 2.2**, límite de FPS personalizado (`20–144 FPS`), **Modo Potato (CPU)**, filtro anisotrópico y resolución retro.
- 🌐 **Lanzador sin recursos del juego**: soporta archivos `.zip` y `.rar` de Steam, música original, sin pérdida de datos al actualizar.
- 🎮 **Pantalla completa 20:9**, **controles táctiles retro con cambio automático a mando**, **HUD de rendimiento arrastrable**, **multijugador local Wi-Fi (LAN)** y **10 idiomas**.
