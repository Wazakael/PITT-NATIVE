<img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> **English** | <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> **Français** | <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> **Español**

> ⚡ **Automatic `.pck` Hot-Patch (`10.19 MB`)** — Existing players on `v1.3.5` / `v1.3.6` receive this update automatically inside the game with **zero Android confirmation** and **instant auto-restart**! New players can install `PITT_NATIVE_v1.3.7.apk` directly.

---

## <img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> What's New in v1.3.7

- 🎯 **Dedicated Contextual `THROW` Touch Button**: Replaced unreliable screen double-tap with a crisp, dedicated contextual **`THROW`** tactile medallion (`86×86`, custom pixel-art launch arrow) right beside `ROT` / `DIST` / `RESET`.
  - Only appears when **holding an object AND the Throw upgrade is unlocked** (zero clutter).
  - **Instant 0 ms response**: 1 tap on **`THROW`** launches immediately (`rMouse` 90 ms pulse), and 1 tap on the screen drops/grabs **instantly**! Draggable/resizable in Touch Layout Editor & translated in all **10 languages**.
- ✨ **Crate, Duck & Pickaxe Shading Artifact Fix (Android Vulkan)**: Audited all scenes & materials across the entire project and disabled broken Subsurface Scattering (`subsurf_scatter_enabled = false`) on all **14 affected materials across 11 scenes** (`crate.tscn`, all duck variants/workbenches/statue, and `pickaxe.tscn`), eliminating red/dark shading artifacts on mobile GPUs and improving GPU efficiency.

---

## <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> Nouveautés v1.3.7

- 🎯 **Bouton Tactile Contextuel `JETER` Dédié** : Remplace le double-tap par un vrai médaillon tactile **`JETER`** (`86×86`, icône pixel-art flèche de lancer) à côté de `ROT` / `DIST` / `RESET`.
  - N'apparaît **que** lorsque tu portes un objet **et** que l'amélioration Lancer (Throw) est débloquée (zéro encombrement).
  - **Réponse instantanée 0 ms** : 1 tap sur **`JETER`** lance immédiatement (`rMouse` maintenu 90 ms), et 1 tap sur l'écran repose/attrape **instantanément** ! Déplaçable dans l'éditeur de touches et traduit dans les **10 langues**.
- ✨ **Correction des Problèmes d'Ombrage (Caisse, Canards & Pioche)** : Audit complet de tous les objets du jeu et désactivation du Subsurface Scattering (`subsurf_scatter_enabled = false`) sur les **14 matériaux concernés (11 scènes : caisse, tous les canards/établis/statue et pioche)**, supprimant définitivement les artefacts d'ombrage sur Vulkan Android tout en allégeant le GPU.

---

## <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> Novedades v1.3.7

- 🎯 **Botón Táctil Contextual `LANZAR` Dedicado**: Reemplaza el doble toque por un botón táctil **`LANZAR`** junto a `ROT` / `DIST` / `RESET` que solo aparece al sostener un objeto con la mejora Lanzar desbloqueada (respuesta instantánea 0 ms, editable y traducido a los **10 idiomas**).
- ✨ **Corrección de Sombreado en Caja, Patos y Pico (Android Vulkan)**: Desactivado `subsurf_scatter_enabled` en los **14 materiales afectados (11 escenas)** tras auditar todos los objetos del juego, eliminando artefactos de sombreado en GPU móviles.

---

## 🔒 APK Integrity & VirusTotal

- **Full APK (New Installs)**: `PITT_NATIVE_v1.3.7.apk` (`118.43 MB` / `124,181,205` bytes)
  - **SHA-256**: `723f0a372d0caa5f71edef84af0c4f279fe5cd76d8474455a2e1d40c47b285a2`
  - **VirusTotal**: https://www.virustotal.com/gui/file/723f0a372d0caa5f71edef84af0c4f279fe5cd76d8474455a2e1d40c47b285a2
  - **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Automatic Hot-Patch (Existing `v1.3.5` / `v1.3.6` Players)**: `PITT_PATCH_v1.3.7.pck` (`10.19 MB` / `10,681,296` bytes — zero-asset script/scene patch, zero EOS secrets)
  - `PATCH_SHA256=d4bfa32a43879592429d8bff55070ab75ec1e1c0dc6b5ccd411458e6d1dc08ed`
