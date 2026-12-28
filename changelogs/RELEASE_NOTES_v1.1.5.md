# P.I.T.T NATIVE — v1.1.5 (Adaptive GPU Cold-Launch Anti-Crash Fix)

> **SHA-256 (`PITT_NATIVE_v1.1.5.apk`)**: `9649641623E7D01A0F1D21C60596216847CA3D1E114881402377812E00A449AA`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/9649641623e7d01a0f1d21c60596216847ca3d1e114881402377812e00a449aa  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place OTA Update**: Tap **Download** directly on the Main Menu banner in `v1.1.2+` to update in-app!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's Fixed in v1.1.5

- **Adaptive GPU Tier Detection (`ressource_warmer.gd` + `loading_screen.gd`)**:
  - **Flagship GPUs** (Adreno 830 / 840 / 850, 740 / 750, Immortalis-G720/G925): full-speed batch loading (`4 resources/frame`) and fast staggered background warm-up.
  - **Mid-Range / Entry-Level GPUs** (e.g. POCO M8 Pro 5G Adreno 810 / Snapdragon 7s Gen 4, Adreno 6xx/710–735, Mali): gentle `1 resource/frame` cold-launch loading right after an APK update (when Android clears the Vulkan shader cache), then fast `3 resources/frame` on every subsequent launch!
- **Staggered Vulkan Shader Warm-Up (`ressource_warmer.gd`)**:
  - Deferred `ResourceWarmer.warm_up()` after initial `world.tscn` compilation and staggered paint shader compilation to **1 material per 1–2 frames** (instead of all simultaneously on a single frame), eliminating first-launch Vulkan watchdog / HyperOS crashes on mid-range phones without slowing down flagships.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Corrections de la v1.1.5

- **Détection automatique du GPU (`ressource_warmer.gd` + `loading_screen.gd`)** :
  - **GPU haut de gamme** (Adreno 830 / 840 / 850, 740 / 750, Immortalis-G720/G925) : chargement pleine vitesse (`4 ressources/frame`).
  - **GPU milieu/entrée de gamme** (POCO M8 Pro 5G Adreno 810 / Snapdragon 7s Gen 4, Adreno 6xx/710–735, Mali) : chargement progressif (`1 ressource/frame`) uniquement au 1er lancement à froid après une MAJ, puis `3 ressources/frame` dès que le cache Vulkan est prêt.
- **Préchauffage shaders Vulkan échelonné (`ressource_warmer.gd`)** : compilation des shaders de peinture **1 par frame** (ou toutes les 2 frames sur milieu de gamme) en arrière-plan, éliminant les crashs au 1er lancement après mise à jour.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Correcciones en v1.1.5

- **Detección automática de GPU**: carga a máxima velocidad (`4 recursos/frame`) en gama alta y carga progresiva en frío en gama media/baja para evitar cierres tras actualizar.
- **Compilación escalonada de shaders Vulkan**: 1 material por frame en segundo plano para evitar el bloqueo del controlador Vulkan en el primer inicio.
