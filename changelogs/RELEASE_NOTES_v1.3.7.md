<img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> **English** | <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> **Français** | <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> **Español**

> ⚡ **Automatic `.pck` Hot-Patch (`10.19 MB`)** — Existing players on `v1.3.5` / `v1.3.6` receive this update automatically inside the game with **zero Android confirmation** and **instant auto-restart**! New players can install `PITT_NATIVE_v1.3.7.apk` directly.

---

## <img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> What's New in v1.3.7

- 🎯 **Touch Double-Tap to Throw Fixed**: When holding an object on touchscreen, single-tap Drop (`lMouse`) now waits `240 ms` so a quick **Double-Tap** cleanly cancels Drop and fires **Throw (`rMouse`)** instead of dropping on the first tap! Empty-hand taps remain instantaneous (`0 ms` delay) for grabbing and clicking switches.
- ✨ **Crate, Duck & Pickaxe Shading Artifact Fix (Android Vulkan)**: Audited all scenes & materials across the entire project and disabled broken Subsurface Scattering (`subsurf_scatter_enabled = false`) on all **14 affected materials across 11 scenes** (`crate.tscn`, all duck variants/workbenches/statue, and `pickaxe.tscn`), eliminating red/dark shading artifacts on mobile GPUs and improving GPU efficiency.

---

## <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> Nouveautés v1.3.7

- 🎯 **Double-Tap Tactile pour Jeter Réparé** : Lorsque tu tiens un objet au tactile, le simple tap pour lâcher (`lMouse`) attend désormais `240 ms` afin qu'un **double-tap** annule le lâcher et déclenche proprement **Jeter (`rMouse`)** au lieu de poser l'objet dès le 1er tap ! Mains vides, le tap reste instantané (`0 ms`) pour attraper et cliquer.
- ✨ **Correction des Problèmes d'Ombrage (Caisse, Canards & Pioche)** : Audit complet de tous les objets du jeu et désactivation du Subsurface Scattering (`subsurf_scatter_enabled = false`) sur les **14 matériaux concernés (11 scènes : caisse, tous les canards/établis/statue et pioche)**, supprimant définitivement les artefacts d'ombrage sur Vulkan Android tout en allégeant le GPU.

---

## <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> Novedades v1.3.7

- 🎯 **Doble Toque Táctil para Lanzar Reparado**: Al sostener un objeto, el toque simple para soltar espera `240 ms` para que un **doble toque** cancele soltar y ejecute **Lanzar (`rMouse`)** de forma fiable. Con las manos vacías, el toque sigue siendo instantáneo.
- ✨ **Corrección de Sombreado en Caja, Patos y Pico (Android Vulkan)**: Desactivado `subsurf_scatter_enabled` en los **14 materiales afectados (11 escenas)** tras auditar todos los objetos del juego, eliminando artefactos de sombreado en GPU móviles.

---

## 🔒 APK Integrity & VirusTotal

- **Full APK (New Installs)**: `PITT_NATIVE_v1.3.7.apk` (`118.43 MB` / `124,180,965` bytes)
  - **SHA-256**: `1b4240d52e2b55704fe979622da0eefd54ab54ed309a60b4319070ad422e06e5`
  - **VirusTotal**: https://www.virustotal.com/gui/file/1b4240d52e2b55704fe979622da0eefd54ab54ed309a60b4319070ad422e06e5
  - **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Automatic Hot-Patch (Existing `v1.3.5` / `v1.3.6` Players)**: `PITT_PATCH_v1.3.7.pck` (`10.19 MB` / `10,680,992` bytes — zero-asset script/scene patch, zero EOS secrets)
  - `PATCH_SHA256=bbc53058055ab064ba566a0831f8dc16d5d8468bbd9992bec912f6582102b744`
