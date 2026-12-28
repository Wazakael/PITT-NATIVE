# P.I.T.T NATIVE — v1.1.4 (8x Faster LAN Join & 6x Faster Scene Loading)

> **SHA-256 (`PITT_NATIVE_v1.1.4.apk`)**: `5592805AE72EB4823E7DE572FCC44B0DE35B6363E943B199E6B37D2ADB02FD7E`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/5592805ae72eb4823e7de572fcc44b0de35b6363e943b199e6b37d2adb02fd7e  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place OTA Update**: Tap **Download** directly on the Main Menu banner in `v1.1.2+` to update in-app!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's Improved in v1.1.4

- **8x Faster Wi-Fi LAN Save Transfer (`net.gd`)**: Removed the Steam-internet `125 ms` per-chunk throttle (`SAVE_CHUNK_INTERVAL`: `0.125 s → 0.016 s`), boosting LAN world sync speed from `256 KB/s` to **`~2 MB/s`**.
- **6x Faster Loading Screen in Solo & Co-op (`loading_screen.gd`)**: Removed the artificial 1-resource-every-2-frames cooldown (`_frame_cooldown = 1 → 0`, batching 3 resources per frame), dramatically cutting loading times on both flagship and mid-range phones.
- **Faster Pool Initialization (`object_pool_manager.gd`)**: Yields every 6 pools while keeping Android's low-RAM pre-allocation cap (`<= 24`).

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Améliorations de la v1.1.4

- **Transfert de partie Wi-Fi LAN 8x plus rapide (`net.gd`)** : suppression du bridage Steam Internet (`SAVE_CHUNK_INTERVAL` passé de `125 ms` à `16 ms`, soit **`~2 Mo/s`** au lieu de `256 Ko/s`).
- **Chargement 6x plus rapide en Solo et en Coop (`loading_screen.gd`)** : suppression du cooldown d'attente à vide entre ressources (3 ressources par frame au lieu de 1 toutes les 2 frames).
- **Initialisation des pools accélérée (`object_pool_manager.gd`)** tout en conservant le gain de RAM mobile de la `v1.1.3`.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Mejoras en v1.1.4

- **Transferencia de partida Wi-Fi LAN 8x más rápida** (`125 ms → 16 ms` por bloque).
- **Pantalla de carga 6x más rápida en Solo y Cooperativo** (3 recursos por frame sin pausas artificiales).
