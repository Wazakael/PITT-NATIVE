> **Major Online Co-op & OTA Update** — `[NATIVE_UPDATE_REQUIRED]` (includes native Epic Online Services `EOSG 3.1.0` Android SDK). Players on `v1.1.2+` can update directly in-app via OTA; future non-native updates will support automatic `.pck` hot-patching!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> English — What's New
- 🌐 **Free Online Co-op (4G/5G, Zero VPN) + LAN Dual Mode (4 Players Max)**:
  - Clicking **Host** now opens a clean modal to choose between **Online (Epic Online Services — P2P NAT Relay + Live Voice Chat)** and **LAN (Local Wi-Fi)**, with anonymous **Device ID** login (no Epic account required!).
  - Shareable **6-character Room Code** + **Touch-scrollable right-side Lobby Browser (`X/4`)** with optional **Password Protection** (pixel-art padlock icon + SHA-256 password prompt) alongside local Wi-Fi auto-discovery & manual IP join.
- 🛡️ **Custom Room Name & Multilingual Anti-Profanity / Anti-Crash Filter (`TextSanitizer`)**:
  - Strict character whitelist (3–24 chars, zero BBCode / zero-width / JSON-breaking glyphs) + anti-bypass multilingual profanity filter (EN, FR, ES, DE, IT, PT, leetspeak & repeated-letter normalization).
- 🎙️ **High-Quality EOS Live Voice Chat (RTC) & Tactile Mic Button**:
  - Hardware acoustic echo cancellation (`platform_aec = true`) + smart mic priority (**1. USB-C/Wired → 2. Built-in/Default → 3. Bluetooth**) + manual mic selector in Pause Menu.
  - **Continuous** or **Push-to-Talk** (with `250 ms` release grace) + remappable **Gamepad / Keyboard PTT button** (`user://voice_settings.cfg`).
  - **Dedicated Retro Touch Mic Button** on Android HUD (multitouch PTT hold / Continuous mute toggle — strictly hidden in Solo, Menus, and LAN).
  - Live speaking indicator (`[VOIX]`), per-player **Mute** & **Volume slider (`0–100%`)** in Pause Menu → Players.
- 🔨 **Host Moderation: Kick & Persistent Block List**:
  - Host-only **Kick** ("Virer") and **Block** ("Bloquer") buttons with double-click confirmation in Pause Menu → Players.
  - Persistent `user://blocked_players.json` + **"Blocked Players"** management panel (with 1-tap **Unblock**) right in the Co-op Menu — blocked players are rejected automatically before spawning.
- ⚡ **Next-Gen Automatic `.pck` OTA Patching + APK Auto-Relaunch**:
  - Future releases with a `.pck` patch download, verify (`GDPC` + optional SHA-256), hot-mount via `load_resource_pack`, and restart in-app automatically (zero Android install prompt!).
  - Added Android `PittPackageReplacedReceiver` (`ACTION_MY_PACKAGE_REPLACED`) so fallback `.apk` updates auto-relaunch the game when installation finishes.
- 📱 **UI & Android Polish**:
  - Fixed **Settings → General** tab overflow on compact screens (all 4 Settings tabs now cleanly wrap inside touch-scrollable containers with visible scrollbars).
  - Fixed **Android Back gesture / button** accidentally quitting the app (`config/quit_on_go_back=false`) — it now cleanly navigates back across all menus.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Français — Nouveautés
- 🌐 **Co-op En Ligne gratuit (4G/5G, sans VPN) + Double mode LAN (4 joueurs max)** :
  - Cliquer sur **Héberger** ouvre désormais le choix **En ligne (Epic Online Services — Relais NAT + Vocal en direct)** ou **LAN (Wi-Fi local)**, avec connexion anonyme **Device ID** (aucun compte Epic demandé !).
  - **Code de salle court (6 car.)** partageable + **navigateur de salons tactile sur la droite (`X/4`)** avec **mot de passe optionnel** (cadenas pixel-art jaune + vérification SHA-256), tout en gardant la découverte Wi-Fi LAN et l'IP directe.
- 🛡️ **Nom de partie personnalisé & Filtre anti-insultes / anti-crash multilingue (`TextSanitizer`)** :
  - Liste blanche stricte (3–24 car., anti-BBCode / caractères invisibles) + filtre anti-contournement multilingue (FR, EN, ES, DE, IT, PT, *leetspeak* et lettres répétées).
- 🎙️ **Chat Vocal EOS haute qualité (RTC) & Bouton Micro tactile** :
  - Annulation d'écho matérielle (`platform_aec = true`) + sélection intelligente du micro (**1. USB-C/Filaire → 2. Intégré → 3. Bluetooth**) + sélecteur manuel dans le Menu Pause.
  - Mode **Continu** ou **Appuyer pour parler (Push-to-Talk)** avec délai de grâce `250 ms` + touche **Manette / Clavier** configurable (`user://voice_settings.cfg`).
  - **Bouton Micro tactile rétro** harmonisé sur le HUD Android (multitouch maintenu en PTT / raccourci Mute en Continu — **totalement masqué** en Solo, Menus et LAN).
  - Indicateur vocal en direct (`[VOIX]`), **Mute** et **Volume individuel (`0–100 %`)** par joueur dans Menu Pause → Joueurs.
- 🔨 **Modération Hôte : Virer & Bloquer (persistant)** :
  - Boutons **Virer** et **Bloquer** (réservés à l'hôte, avec confirmation) dans le Menu Pause → Joueurs.
  - Liste persistante (`user://blocked_players.json`) gérable depuis le panneau **« Joueurs bloqués »** du Menu Coop (avec bouton **Débloquer**) — blocage automatique dès l'entrée avant apparition.
- ⚡ **Mises à jour OTA `.pck` automatiques + Relance auto `.apk`** :
  - Les futurs patchs `.pck` se téléchargent, se vérifient (`GDPC` + SHA-256), s'appliquent et redémarrent le jeu automatiquement sans écran Android !
  - Ajout du `BroadcastReceiver` Android (`ACTION_MY_PACKAGE_REPLACED`) pour relancer le jeu tout seul après une mise à jour `.apk` de secours.
- 📱 **Finitions UI & Android** :
  - Correction du défilement tactile dans **Options → Général** (tous les onglets sont désormais entièrement défilables au doigt sans coupure).
  - Correction du **geste / bouton Retour Android** qui ne quitte plus le jeu (`config/quit_on_go_back=false`) mais revient proprement au menu précédent.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Español — Novedades
- 🌐 **Cooperativo Online gratuito (4G/5G, sin VPN) + Modo Dual LAN (máx. 4 jugadores)** mediante **Epic Online Services (`EOSG 3.1.0`)** con inicio anónimo por **Device ID** (sin cuenta Epic), **código de sala (6 car.)** y **lobbies públicos (`X/4`)** con **contraseña opcional (candado)**.
- 🛡️ **Nombre de partida personalizado y filtro multilingüe (`TextSanitizer`)** anti-insultos (ES, EN, FR, DE, IT, PT, *leetspeak*) y anti-crash.
- 🎙️ **Chat de voz EOS RTC de alta calidad**: cancelación de eco por hardware (`platform_aec`), selección inteligente de micrófono (**USB-C/Cable → Integrado → Bluetooth**), modo **Continuo / Pulsar para hablar (PTT)** con botón de mando configurable, **botón táctil de micrófono** (solo visible en multijugador Online), volumen y mute individual.
- 🔨 **Moderación del anfitrión**: **Expulsar** y **Bloquear** (lista persistente en `user://blocked_players.json` con panel de desbloqueo en el menú Coop).
- ⚡ **Actualizaciones OTA `.pck` automáticas** con reinicio interno directo + relanzamiento automático en actualizaciones `.apk` (`ACTION_MY_PACKAGE_REPLACED`).
- 📱 **Mejoras de interfaz y Android**: desplazamiento táctil corregido en **Ajustes → General** y gesto **Atrás de Android** sin cerrar la app (`config/quit_on_go_back=false`).

---

## 🔒 APK Integrity & VirusTotal
- **File**: `PITT_NATIVE_v1.3.0.apk` (`124,141,617` bytes)
- **SHA-256**: `214844151f307ce8234376e7c36e0fe2cfb35d7aa6533174c5a4806fce44bf5b`
- **VirusTotal**: https://www.virustotal.com/gui/file/214844151f307ce8234376e7c36e0fe2cfb35d7aa6533174c5a4806fce44bf5b
- **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Package ID**: `com.froke.projectpitt` (`versionCode: 12`, `versionName: 1.3.0`)
- **Zero copyrighted assets** & **Zero `Lossless.dll`** included.
