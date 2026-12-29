<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### ❄️ Permanent Thermal Fix — Smart 2-Stage Thermal Governor (ON by default on Android)
- **Active Protection Even When Perf HUD Is Hidden**: Fixed a bug where Thermal Guard & Low-Battery Auto-Save stopped running whenever the Perf HUD bar was hidden.
- **Stage 1 (`[COOL1]` at 68 °C CPU / 41 °C Battery)**: Automatically disables heavy SSAO and trims volumetric fog to `24×24` while keeping your **exact FPS**, **shadows**, and **red Pit halo** intact.
- **Stage 2 (`[COOL2]` at 78 °C CPU / 43 °C Battery)**: Gently trims render scale (`-12%`, min `40%`) and caps FPS to `60` (`48 FPS` emergency cap at `85 °C`), completely preventing `90–95 °C` thermal runaway on flagship SoCs (Snapdragon 8 Elite, etc.). Automatically restores full settings once cool (`<= 58 °C`).
- **Cooler `Medium` Preset**: Disables SSAO (the #1 mobile GPU thermal hog) and uses `1024px` 16-bit positional shadow atlas on `Medium` while keeping crisp directional shadows and the red Pit halo.
- **Menu & Solo Cooldown**: Caps Main/Pause menus to `45 FPS` (when LSFG is off) and throttles native `IEOS.tick()` to `10 Hz` outside active Co-op sessions.

### 🏆 Top 50 Leaderboard Right-Edge Spacing
- Added comfortable right-edge margin (`>= 38 px`) to the Main Menu Top 50 Leaderboard panel so it is no longer glued to the right edge on square-screen phones (e.g. Nubia Z80 Ultra).

### 📦 Instant 10 MB OTA Patch (`v1.4.12` → `v1.4.13`)
- Players already on **`v1.4.12`** can update directly in-app via the **10.24 MB `.pck` OTA patch** — no APK reinstall required!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### ❄️ Correction Thermique Définitive — Gouverneur Intelligent à 2 Paliers (activé par défaut sur Android)
- **Protection active même barre Perf masquée** : corrige le bug où `Thermal Guard` et la sauvegarde d'urgence batterie faible ne tournaient plus quand la barre Perf était cachée.
- **Palier 1 (`[COOL1]` à 68 °C CPU / 41 °C batterie)** : désactive le SSAO et passe le brouillard volumétrique en `24×24` tout en gardant vos **FPS**, vos **ombres** et le **halo rouge du trou** intacts.
- **Palier 2 (`[COOL2]` à 78 °C CPU / 43 °C batterie)** : réduit doucement l'échelle (`-12 %`, min `40 %`) et plafonne à `60 FPS` (`48 FPS` d'urgence à `85 °C`), empêchant définitivement les pics à `90–95 °C` sur SoC flagship (Snapdragon 8 Elite, etc.). Restaure automatiquement tout dès que la température redescend (`<= 58 °C`).
- **Profil `Moyen` beaucoup plus frais** : SSAO désactivé en `Moyen` (-10 à -15 °C sans perte visuelle notable) + ombres positionnelles `1024 px` 16-bit tout en conservant le halo rouge du trou.
- **Refroidissement Menus & Solo** : `45 FPS` dans les menus (hors LSFG) et `IEOS.tick()` cadencé à `10 Hz` hors session Coop.

### 🏆 Marge du Classement Top 50
- Ajout d'une marge confortable (`>= 38 px`) sur le bord droit du Classement Top 50 afin qu'il ne soit plus collé au bord sur les écrans carrés (Nubia Z80 Ultra).

### 📦 Patch OTA Instantané de 10 Mo (`v1.4.12` → `v1.4.13`)
- Les joueurs déjà en **`v1.4.12`** reçoivent directement le **patch OTA `.pck` de 10,24 Mo** dans le jeu — aucune réinstallation d'APK nécessaire !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### ❄️ Control Térmico Definitivo en 2 Fases y Margen del Ranking Top 50
- **Gobernador térmico en 2 fases** (activo por defecto en Android, incluso con la barra Perf oculta): Fase 1 a `68 °C` (desactiva SSAO), Fase 2 a `78 °C` (`-12 %` escala + límite `60/48 FPS`), evitando picos de `90–95 °C`.
- **Perfil Medio más fresco**: SSAO desactivado + sombras posicionales `1024 px` 16-bit + enfriamiento a `45 FPS` en menús + `IEOS.tick()` a `10 Hz` en solitario.
- **Ranking Top 50**: mayor margen derecho (`>= 38 px`) en pantallas cuadradas.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.4.13.apk` | `124,231,632` bytes (`118.48 MB`) | `e8d82c649e388d0e32ced583c9de4535311bdf8ff5a10d2e47215029d28f2a8e` |
| `PITT_PATCH_v1.4.13.pck` | `10,732,496` bytes (`10.24 MB`) | `b52361d5a86362cd95507428528bb24fd73333f7537652188151ad092e548f1e` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/e8d82c649e388d0e32ced583c9de4535311bdf8ff5a10d2e47215029d28f2a8e

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.12
PATCH_SHA256=b52361d5a86362cd95507428528bb24fd73333f7537652188151ad092e548f1e
-->
