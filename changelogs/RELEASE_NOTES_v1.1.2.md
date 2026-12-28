# P.I.T.T NATIVE — v1.1.2 (Direct In-App OTA Auto-Updater)

> **SHA-256 (`PITT_NATIVE_v1.1.2.apk`)**: `1A067EB0C925CA3B0BEFE5DB6C4F86431C99C994C3A92C5B96C9A7B0131DBF2D`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/1a067eb0c925ca3b0befe5db6c4f86431c99c994c3a92c5b96c9a7b0131dbf2d  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place Update**: Install directly over `v1.0.0`, `v1.1.0`, or `v1.1.1` — keeps all Steam game data, saves, settings, touch layout, and `Lossless.dll` intact!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's New in v1.1.2

- **Direct In-App OTA Self-Updater (`GodotApp.java` + `update_checker.gd`)**:
  - Tapping **Download** on the Main Menu update banner on Android now **downloads the new signed APK directly inside the app** (no browser / no GitHub page needed!), with live progress (`%` and `MB / MB`) shown directly on the banner.
  - Validates APK integrity (`PK\x03\x04` header + file size check) before launching Android's native **Update P.I.T.T NATIVE?** installer via dedicated `PittOtaFileProvider`.
  - Automatically guides the user to enable *"Install unknown apps"* on the first update and resumes installation immediately on return.
- Includes all **v1.1.1** Wi-Fi LAN Co-op fixes (1:1 host carried entity sync, kinematic 60 FPS interpolation, fixed multi-entity ghost gluing, zero vibration, 60 Hz LAN physics lock) and **v1.1.0** features (Touch Layout Editor, 10-Language UI, Quick Profiles, Bug Report Exporter).

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Nouveautés de la v1.1.2

- **Mise à jour OTA directe dans l'application (`GodotApp.java` + `update_checker.gd`)** :
  - Cliquer sur **Télécharger** sur le bandeau du menu principal télécharge désormais directement le nouvel APK signé **en arrière-plan dans le jeu** (sans ouvrir GitHub dans le navigateur), avec progression en direct (`%` et `Mo / Mo`).
  - Vérifie l'intégrité de l'APK puis ouvre directement la fenêtre native Android **« Mettre à jour P.I.T.T NATIVE ? »** via `PittOtaFileProvider` (avec gestion automatique de la permission *Sources inconnues* au premier coup).
- Inclut tous les correctifs **v1.1.1** (synchronisation 1:1 Wi-Fi LAN Co-op, suppression des vibrations et du collage fantôme) et les nouveautés **v1.1.0** (Éditeur tactile, 10 langues, Profils rapides, Rapport de bug).

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Novedades en v1.1.2

- **Actualización OTA directa dentro de la app**: pulsar **Descargar** en el aviso del menú principal ahora descarga el APK directamente en segundo plano con progreso en vivo (`%` y `MB`) y abre el instalador nativo de Android sin salir al navegador.
- Incluye todas las correcciones de cooperativo Wi-Fi LAN de la **v1.1.1** y el editor táctil / perfiles rápidos de la **v1.1.0**.
