# P.I.T.T NATIVE — v1.1.1 (Wi-Fi LAN Co-op Hotfix)

> **SHA-256 (`PITT_NATIVE_v1.1.1.apk`)**: `90AFFD61CCBA45CA072921ECFF36C613980DF7E09E2D63737DD097AAE3592F74`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/90affd61ccba45ca072921ecff36c613980df7e09e2d63737dd097aae3592f74  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place Update**: Install directly over `v1.0.0` or `v1.1.0` — keeps all Steam game data, saves, settings, touch layout, and `Lossless.dll` intact!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's Fixed in v1.1.1

- **1:1 Host Carried Entity Sync (`net_world.gd`)**:
  - Host's currently carried object (`_my_picked`) now receives top network priority in every 30 Hz state packet, even when held steady or surrounded by 50+ moving objects.
  - On guests, entities held by the host or another player are now cleanly frozen in kinematic mode (`FREEZE_MODE_KINEMATIC`) and smoothly interpolated at 60 FPS — eliminating collision fighting, jitter, and visual offset.
- **Fixed "Host Carrying Multiple Entities" Ghost-Gluing Bug (`coop_ride.gd` & `net_world.gd`)**:
  - Restricted `coop_ride` content-gluing strictly to actual containers (boxes, crates, panels, trays, carts, cushions) instead of any nearby item within 20 cm, and reduced stale rider timeout from `5000 ms` to `650 ms`.
- **Eliminated LAN Physics Vibration (`net_world.gd` & `post_process_manager.gd`)**:
  - Disabled low-speed vertical dead-reckoning (`< 0.4 m/s`) that pushed resting piles into the floor, replaced micro-snap teleports with smooth `lerp`/`slerp` blending, and locked physics tick rate to `60 Hz` during LAN sessions (even if one phone uses Potato Mode).

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Corrections de la v1.1.1

- **Synchronisation 1:1 des objets portés par l'hôte (`net_world.gd`)** :
  - L'objet porté par l'hôte est désormais prioritaire à chaque paquet réseau 30 Hz, même immobile ou au milieu de 50+ entités.
  - Côté invité, tout objet porté par un autre joueur passe en mode cinématique avec interpolation fluide à 60 FPS : plus de décalage ni de vibration.
- **Correction du bug « l'hôte porte plusieurs entités » (`coop_ride.gd` & `net_world.gd`)** :
  - Le collage automatique d'objets portés est désormais réservé uniquement aux vrais conteneurs (boîtes, caisses, plateaux, panneaux) et le timeout est réduit de `5000 ms` à `650 ms`.
- **Suppression des vibrations physiques en LAN (`net_world.gd` & `post_process_manager.gd`)** :
  - Coupure de l'extrapolation sur les tas lents (`< 0,4 m/s`), lissage doux (`lerp`/`slerp`) sur les micro-écarts, et verrouillage de la physique à `60 Hz` en session Coop LAN (même avec le Mode Potato actif).

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Correcciones en v1.1.1

- **Sincronización 1:1 de objetos cargados por el anfitrión**: prioridad máxima en cada paquete 30 Hz e interpolación cinemática fluida a 60 FPS en el cliente.
- **Corregido el bug de «múltiples entidades pegadas al anfitrión»**: `coop_ride` ahora solo agrupa objetos dentro de contenedores reales (cajas, bandejas, paneles) con timeout reducido a `650 ms`.
- **Eliminación de vibraciones físicas en LAN**: suavizado `lerp`/`slerp`, sin extrapolación en pilas quietas y física fijada a `60 Hz` durante sesiones cooperativas LAN.
