# P.I.T.T NATIVE — v1.2.0 (Quality-of-Life, Touch Pro, Adaptive GPU & Lighting Polish)

> **SHA-256 (`PITT_NATIVE_v1.2.0.apk`)**: `560A9D5F2AA6578EE7B421573277D30C24A16168ECB92A38FE22F8C1A9AF7AF7`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/560a9d5f2aa6578ee7b421573277d30c24a16168ecb92a38fe22f8c1a9af7af7  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place OTA Update**: If you are on `v1.1.2+`, tap **Download** directly on the Main Menu banner to download and install in-app without opening a browser!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's New in v1.2.0

### 🎮 Touch Controls Pro & Gamepad Comfort
- **Touch Camera Sensitivity Slider (`50% → 250%`)**: Fine-tune right-half touch look speed in **Settings → General** (saved in `touch_layout.cfg`).
- **Touch Haptics / Vibration (`ON / OFF`)**: Crisp subtle tactile feedback (`10–18 ms`) when pressing touch buttons, grabbing, or double-tap throwing.
- **Keep Screen Awake (`screen_set_keep_on`)**: Prevents Android from dimming or locking the display while playing with a Bluetooth/USB-C gamepad.

### 🛡️ Adaptive GPU Cold-Launch Anti-Crash & Lighting Polish
- **Accurate GPU Tier Detection (`ressource_warmer.gd` + `loading_screen.gd`)**:
  - **Flagship GPUs (`Adreno 830 / 840 / 850`, `Adreno 740 / 750`, `Immortalis-G720 / G925`)**: full-speed batch loading (`4 resources/frame`), fast staggered shader warm-up (`1 material/frame`), and upgraded **`64×64` volumetric fog froxels** for cleaner red fog halos around the center tube.
  - **Mid-Range & Entry-Level GPUs (`Adreno 810` / Snapdragon 7s Gen 4, `Adreno 6xx / 710–735`, `Mali-G5xx / G6xx`)**: gentle `1 resource/frame` cold-launch loading right after an APK update + staggered Vulkan shader warm-up (**1 material every 2 frames**, `32×32` volumetric fog) to prevent Vulkan watchdog / OS ANR crashes, then fast `3 resources/frame` on every subsequent launch!
- **Fixed Red Tube Bleed (`MawLight`)**: Automatically softens `MawLight` intensity (`100 → 45`) when shadows are disabled (`Low` / `Potato`) so red light doesn't bleed strangely through the rim onto the overhead tube.

### 🌐 LAN Co-op & OTA Updater Polish
- **Live LAN Ping in Performance HUD**: Shows real-time `PING Xms` (color-coded green / yellow / red) in both Inline and Compact HUD modes during Wi-Fi Co-op sessions.
- **1-Click « Copy IP » Button**: Added directly next to your Wi-Fi LAN IP when hosting a Co-op lobby.
- **Manual « Check for Updates » Button**: Check for new GitHub releases anytime from **Settings → General** (with installed version `v1.2.0` displayed) — translated across all **10 languages**.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Nouveautés de la v1.2.0

### 🎮 Tactile Pro & Confort Manette
- **Slider « Sensibilité caméra tactile » (`50 % → 250 %`)** dans **Paramètres → Général** (sauvegardé dans `touch_layout.cfg`).
- **Vibrations tactiles haptiques (`ON / OFF`)** : micro-retour haptique discret sur les boutons, l'attrapage et le lancer.
- **Écran toujours allumé** : empêche le téléphone de se mettre en veille quand on joue à la manette Bluetooth / USB-C.

### 🛡️ Anti-Crash GPU Adaptatif & Correction des Lueurs Rouges
- **Détection GPU précise** :
  - **GPU haut de gamme (`Adreno 830 / 840 / 850`, `Adreno 740 / 750`, `Immortalis-G720 / G925`)** : chargement pleine vitesse (`4 ressources/frame`), préchauffage rapide (`1 matériau/frame`) et brouillard volumétrique fin **`64×64`**.
  - **GPU milieu / entrée de gamme (`Adreno 810` / Snapdragon 7s Gen 4, `Adreno 6xx / 710–735`, `Mali`)** : chargement progressif à froid (`1 ressource/frame`) après une mise à jour + compilation shaders Vulkan échelonnée (**1 matériau toutes les 2 frames**), puis `3 ressources/frame` dès le lancement suivant.
- **Correction des lueurs rouges sur le tube (`MawLight`)** : adoucit `MawLight` en preset Bas/Potato (sans ombres) pour éviter les fuites rouges bizarres.

### 🌐 Coop LAN & Mises à jour OTA
- **Ping LAN en direct (`PING Xms`)** intégré au HUD de performance (modes En ligne & Compact).
- **Bouton « Copier IP » en 1 clic** dans le menu Coop LAN.
- **Bouton manuel « Vérifier les mises à jour (v1.2.0) »** dans **Paramètres → Général** — le tout traduit dans les **10 langues**.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Novedades en v1.2.0

- **Sensibilidad de cámara táctil (`50%–250%`)**, **vibración háptica (`ON/OFF`)** y **pantalla siempre encendida** para jugar con mando.
- **Detección precisa de GPU** (separa Adreno 810 gama media de Adreno 830/840 gama alta) con compilación escalonada de shaders Vulkan anti-crash y **corrección del brillo rojo en el tubo central**.
- **Ping LAN en vivo (`PING Xms`)** en el HUD de rendimiento, botón **«Copiar IP»** en 1 toque y **botón manual de búsqueda de actualizaciones** en los 10 idiomas.
