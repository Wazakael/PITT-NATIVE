# P.I.T.T NATIVE — v1.1.3 (Mid-Range Android RAM, Loading & LAN Stability Fix)

> **SHA-256 (`PITT_NATIVE_v1.1.3.apk`)**: `CB4661BD9599C503E8B4462EA4EBC0FE3CE64056B941F6C1EFEC843C083CD0FD`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/cb4661bd9599c503e8b4462ea4ebc0fe3ce64056b941f6c1efec843c083cd0fd  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place OTA Update**: If you are on `v1.1.2`, tap **Download** directly on the Main Menu banner to update in-app without opening a browser!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's Fixed in v1.1.3

- **70% Lower Initial RAM Spike & 2–3x Faster World Loading on Android (`object_pool_manager.gd`)**:
  - Scaled initial pool pre-allocation on Android (capped at `24` per type instead of PC-sized `100–200` upfront; pools still grow dynamically on demand with zero gameplay impact) and yielded every 2 pools to prevent HyperOS/MIUI ANR & OOM kills on mid-range phones (e.g. POCO M8 Pro 5G).
- **Android Large Heap Enabled (`AndroidManifest.xml`)**:
  - Added `android:largeHeap="true"` to prevent aggressive OS Low-Memory-Killer terminations during first-run shader compilation and LAN world joins.
- **Doubled LAN Join Timeout (`net.gd`)**:
  - Increased `PEER_TIMEOUT_MS` from `15 s` to `30 s` so slower mid-range devices never get dropped while loading a co-op world.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Corrections de la v1.1.3

- **Pic RAM réduit de ~70 % et chargement 2 à 3x plus rapide sur Android (`object_pool_manager.gd`)** :
  - Pré-allocation initiale des pools adaptée mobile (plafonnée à `24` au démarrage au lieu de `100–200` PC, avec création dynamique à la volée inchangée en jeu) pour éviter les crashs OOM/ANR sous HyperOS/MIUI (ex. POCO M8 Pro 5G).
- **`android:largeHeap="true"` activé (`AndroidManifest.xml`)** : protège le jeu contre le Low-Memory-Killer pendant la compilation des shaders et l'entrée en partie LAN.
- **Timeout réseau LAN doublé (`net.gd`)** : `PEER_TIMEOUT_MS` passé de `15 s` à `30 s` pour les smartphones milieu de gamme.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Correcciones en v1.1.3

- **~70% menos pico de RAM y carga 2–3x más rápida en Android**: preasignación inicial de pools optimizada para móviles (evita cierres OOM/ANR en HyperOS/MIUI).
- **`android:largeHeap="true"` activado** y **timeout LAN ampliado de `15 s` a `30 s`** para teléfonos de gama media.
