<img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> **English** | <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> **Français** | <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> **Español**

---

## <img src="https://flagcdn.com/24x18/gb.png" width="24" alt="EN" /> English

### 🏆 Native Android Achievements (23/23) + Golden In-Game Banner (~99% Playable!)
- **All 23 Game Achievements Unlocked Locally on Android**: Every achievement from the PC version (`QWACK`, `KACHING`, `FIESTA`, `WEIRD`, `MORE`, `EXTRA`, `MEGA`, `GAMBLING`, `FAST`, `STUFFED`, `RICH`, `UP`, `HEAVY`, `OPEN`, `INVISIBLE`, `SECRET`, `LOOP`, `BAD`, `MESS`, `LAG`, `CONSUMERISM`, `END_MAIN`, `END_SECRET`) is now evaluated, unlocked, and saved locally in `user://achievements.cfg`.
- **Animated Golden Achievement Toast**: Sleek P.I.T.T.-styled golden popup with haptic/controller rumble whenever you unlock a new achievement in gameplay.

### 📊 New Main Menu "Statistics" Modal (Statistics + Achievements Tabs)
- Added a dedicated **Statistics** button on the Main Menu (localized in 10 languages) with **2 tabs**:
  - **📊 Statistics**: Best Save Balance, Global Top 50 Rank, Achievements Progress (`X / 23`), Products Consumed, Best Combo, Peak Production Rate, and Active Save Slots.
  - **🏆 Achievements**: Touch-scrollable Trophy Room showing all 23 achievements with unlocked/locked badges and descriptions.

### 🌍 Global Top 50 Leaderboard — Unlimited BigInt Scores, Podium & Quick-Scroll
- **Unlimited BigInt Score Support (`M / B / T / Qa / Qi / Sx / Oc / Dc+`)**: Monotonic hybrid encoding inside EOS int32 supports astronomically large late-game balances (`1,000,000,000,000,000+`) while staying 100% backwards-compatible with all existing scores.
- **Top 3 Podium & "Me" (`🎯`) Button**: Gold (`🥇`), Silver (`🥈`), and Bronze (`🥉`) podium highlights, a 1-tap `🎯` button in the footer that scrolls straight to your row, and comfortable right-edge spacing (`>= 38 px`) on square-screen phones (e.g. Nubia Z80 Ultra).

### 🎙️ Co-op Voice Audio Ducking & 🎮 Synchronized Gamepad Rumble
- **Co-op Voice Audio Ducking**: Automatically lowers the game's Music bus (`-7 dB`) whenever a teammate speaks on EOS Voice Chat, then smoothly restores it when they stop.
- **Gamepad Rumble**: Synchronized controller vibration on Mega Combos, Chain Combos, Phase transitions, and Achievement unlocks (respects the Accessibility Vibrations toggle).

### ❄️ Thermal & Engine Optimizations + Dead-Code Cleanup
- **Optional 2-Stage Thermal Governor (OFF by default)**: Enable in **Options → General** (`Thermal Guard`) for automatic 2-stage cooling (`[COOL1]` at `68 °C` trims SSAO/fog; `[COOL2]` at `78 °C` trims scale `-12%` & caps FPS at `60/48` — active even when the Perf HUD bar is hidden).
- **Cooler `Medium` Preset**: Disables heavy SSAO and uses `1024px` 16-bit positional shadow maps while keeping crisp directional shadows and the red Pit halo.
- **Late-Game Physics & Menu Cooldown**: Faster rigidbody sleep thresholds on Android when 100+ objects pile up, `45 FPS` menu cooldown (outside LSFG), `IEOS.tick()` throttled to `10 Hz` outside Co-op, and removed dead legacy `shaders/frame_gen/` files.

### 📦 Instant 10 MB OTA Patch (`v1.4.12` → `v1.5.0`)
- Players already on **`v1.4.12`** can update directly in-app via the **10.24 MB `.pck` OTA patch** — no APK reinstall required!

---

## <img src="https://flagcdn.com/24x18/fr.png" width="24" alt="FR" /> Français

### 🏆 Succès Natifs Android (23/23) + Bannière Dorée en Jeu (~99 % Jouable !)
- **Les 23 succès du jeu réactivés en local sur Android** : tous les succès PC (`QWACK`, `KACHING`, `FIESTA`, `WEIRD`, `MORE`, `EXTRA`, `MEGA`, `GAMBLING`, `FAST`, `STUFFED`, `RICH`, `UP`, `HEAVY`, `OPEN`, `INVISIBLE`, `SECRET`, `LOOP`, `BAD`, `MESS`, `LAG`, `CONSUMERISM`, `END_MAIN`, `END_SECRET`) se débloquent et se sauvegardent localement (`user://achievements.cfg`).
- **Bannière dorée animée en jeu** avec vibration haptique/manette à chaque succès débloqué.

### 📊 Nouveau Menu « Statistiques » (Onglets Statistiques + Succès)
- Nouveau bouton **Statistiques** directement sur le Menu Principal (traduit dans les 10 langues) avec **2 onglets** :
  - **📊 Statistiques** : Meilleur solde, Rang Top 50 Global, Progression Succès (`X / 23`), Objets avalés, Meilleur Combo, Cadence Max, Slots actifs.
  - **🏆 Succès** : Salle des trophées tactile affichant les 23 succès avec icônes, descriptions et statut débloqué/verrouillé.

### 🌍 Classement Top 50 — Scores Illimités BigInt, Podium & Bouton « Moi »
- **Support des scores illimités (`M / B / T / Qa / Qi / Sx / Oc / Dc+`)** : encodage hybride ordre-exact compatible avec les très gros scores de fin de partie (`1 000 000 000 000 000+`) tout en restant 100 % rétrocompatible avec les scores actuels.
- **Podium Top 3 (`🥇 🥈 🥉`) & Bouton `🎯`** : mise en avant Or/Argent/Bronze, bouton rapide `🎯` qui scrolle directement sur votre ligne, et marge droite confortable (`>= 38 px`) sur écrans carrés (Nubia Z80 Ultra).

### 🎙️ Baisse Auto Musique en Vocal Coop & 🎮 Vibrations Manette (Rumble)
- **Audio Ducking Vocal Coop** : baisse automatiquement la musique (`-7 dB`) dès qu'un coéquipier parle en vocal EOS, puis remonte en douceur dès qu'il s'arrête.
- **Vibrations Manette** : vibrations synchronisées sur les Méga Combos, Chaînes, changements de Phase et Succès (liées au réglage Vibrations dans Accessibilité).

### ❄️ Optimisations Thermiques, Physique Late-Game & Nettoyage
- **Gouverneur Thermique 2 paliers (OFF par défaut)** : activable dans **Options → Général** (`Thermal Guard`) — Palier 1 `[COOL1]` à `68 °C` (SSAO/brouillard), Palier 2 `[COOL2]` à `78 °C` (`-12 %` échelle + `60/48 FPS`), fonctionne même barre Perf masquée.
- **Profil `Moyen` plus frais** : SSAO désactivé + ombres positionnelles `1024 px` 16-bit tout en préservant le halo rouge du trou.
- **Physique late-game & nettoyage** : mise en veille plus rapide des objets immobiles (100+ objets au sol), `45 FPS` dans les menus (hors LSFG), `IEOS.tick()` à `10 Hz` hors Coop, et suppression complète du code mort `shaders/frame_gen/`.

### 📦 Patch OTA Instantané de 10 Mo (`v1.4.12` → `v1.5.0`)
- Les joueurs déjà en **`v1.4.12`** reçoivent directement le **patch OTA `.pck` de 10,24 Mo** dans le jeu — aucune réinstallation d'APK nécessaire !

---

## <img src="https://flagcdn.com/24x18/es.png" width="24" alt="ES" /> Español

### 🏆 Logros Nativos Android (23/23), Estadísticas, Top 50 BigInt y Optimizaciones (~99% Jugable)
- **23/23 Logros Nativos** guardados en local con banner dorado animado + nuevo botón **Estadísticas** en el Menú Principal (pestañas **Estadísticas** y **Logros**).
- **Top 50 Global**: soporte de puntuaciones ilimitadas (`M / B / T / Qa / Qi / Sx...`), podio `🥇 🥈 🥉`, botón `🎯` para ir a tu fila y margen derecho cómodo (`>= 38 px`).
- **Audio Ducking en voz Coop**, **Vibración de mando (Rumble)**, **Thermal Guard en 2 fases (OFF por defecto)**, perfil **Medio** más fresco sin SSAO y sueño físico más rápido en late-game.

---

## 🔒 APK Integrity & VirusTotal

| File | Size | SHA-256 |
|---|---|---|
| `PITT_NATIVE_v1.5.0.apk` | `124,243,323` bytes (`118.49 MB`) | `009f5455f8ca7c696ec00c888da1c52e5e3a0a8c8f3a011e167e26f9c38b700a` |
| `PITT_PATCH_v1.5.0.pck` | `10,737,716` bytes (`10.24 MB`) | `fbc87a7e6cad2e91bf973b5eadd920bbbfcdedfbc4e309ab0e71195577974edc` |

- **VirusTotal Scan**: https://www.virustotal.com/gui/file/009f5455f8ca7c696ec00c888da1c52e5e3a0a8c8f3a011e167e26f9c38b700a

<!-- OTA_METADATA
MIN_APK_VERSION=1.4.12
PATCH_SHA256=fbc87a7e6cad2e91bf973b5eadd920bbbfcdedfbc4e309ab0e71195577974edc
-->
