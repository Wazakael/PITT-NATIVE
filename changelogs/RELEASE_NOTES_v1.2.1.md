# P.I.T.T NATIVE — v1.2.1 (Drop-In LAN Co-op, Dynamic Hz FPS, LSFG Flow Scale & UI Polish)

> **SHA-256 (`PITT_NATIVE_v1.2.1.apk`)**: `C54CC95223256D352CBE4A42FACF8E96C5E890FC562F45470FFA8DE11D0ABBF3`  
> **VirusTotal Security Scan**: https://www.virustotal.com/gui/file/c54cc95223256d352cbe4a42facf8e96c5e890fc562f45470ffa8de11d0abbf3  
> **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`  
> **Seamless In-Place OTA Update**: Tap **Download** on the Main Menu banner in `v1.1.2+` to update directly in-app!

---

## <img src="https://flagcdn.com/24x18/gb.png" width="22" alt="EN" /> What's New in v1.2.1

### 🌐 Wi-Fi LAN Co-op Upgrades
- **Drop-In Mid-Game Join (`net.gd` + `coop_menu.gd`)**: Hosts can now tap **Host → Play** immediately alone; persistent UDP LAN broadcasting keeps your running session visible on Wi-Fi so friends can **join mid-game in 1 tap**.
- **Custom LAN Nickname (`enet_transport.gd` + `lan_discovery.gd` + `coop_menu.gd`)**: Set your own player name in the Co-op menu (saved in `lan_profile.cfg`) instead of raw Android device model codes — displayed in LAN discovery and above your character.
- **Spaced-Out Co-op UI**: Enlarged touch buttons (`520×56` LAN entries, `360×56` IP input, `180×50` Copy IP) with full gamepad focus navigation.

### ⚡ Dynamic Hz FPS, LSFG Thermals & Settings Touch Polish
- **Dynamic Refresh-Rate-Aware FPS Limit Dropdown (`visuals_menu.gd`)**:
  - Automatically detects your screen's live refresh rate (`60 / 90 / 120 / 144 / 165 Hz`) and lists its **exact integer Swappy/V-Sync divisors** (`144 Hz → 36/48/72/144`, `120 Hz → 30/40/60/120`, `90 Hz → 30/45/90`, `60 Hz → 20/30/60`).
  - The **Custom FPS slider** is hidden by default and only appears when **Custom** is selected.
- **`LSFG Flow Scale` (`50% / 65% / 75% / 100%`)**: Lowering LSFG optical flow scale (`65%` default, `50%` coolest) cuts LSFG's GPU workload by up to **4×** for lower temperatures and better battery life.
- **1-Click « Reset Graphics to Defaults » Button**: Instantly restores optimal mobile graphics defaults in **Settings → PostProcess** without touching saves or touch layout.
- **Settings Menu Touch UI Polish**:
  - **Harmonized Typography** across all added settings rows (`36 px` titles, `26 px` dropdowns/checkboxes/values, `22 px` action buttons, `18 px` notes).
  - **Larger Touch Hitboxes & 16 px Scroll Deadzone** so quick taps never accidentally scroll.
  - **Strict Slider Scroll Lock**: Adjusting any slider locks vertical page scrolling until released.
  - Full **10-language** translations across all new options.

---

## <img src="https://flagcdn.com/24x18/fr.png" width="22" alt="FR" /> Nouveautés de la v1.2.1

### 🌐 Coop Wi-Fi LAN amélioré
- **Drop-In en cours de partie** : l'hôte peut lancer **Héberger → Jouer seul** sans attendre, et la partie reste visible en Wi-Fi LAN pour qu'un ami **rejoigne en cours de partie en 1 clic**.
- **Pseudo LAN personnalisable** : choisissez votre vrai pseudo dans le menu Coop (au lieu du code modèle du téléphone), affiché dans la liste Wi-Fi et au-dessus de votre personnage.
- **Menu Coop aéré** et 100 % navigable au tactile et à la manette.

### ⚡ FPS par Hz, LSFG Flow Scale & Refonte Tactile des Paramètres
- **Paliers FPS dynamiques selon les Hz réels de l'écran** (`60 / 90 / 120 / 144 / 165 Hz`) avec diviseurs entiers exacts + **barre FPS personnalisée conditionnelle** (visible uniquement si **Personnalisé** est choisi).
- **`LSFG Flow Scale` (`50 % / 65 % / 75 % / 100 %`)** : réduit fortement la chauffe GPU de LSFG (`65 %` par défaut, `50 %` divise par 4 le travail GPU de LSFG).
- **Bouton « Réinitialiser les graphismes » en 1 clic** dans *PostProcess*.
- **Interface Paramètres harmonisée** : tailles de texte unifiées, zones cliquables agrandies, seuil anti-faux scroll (`16 px`) et **verrouillage strict du scroll quand on règle un slider** — le tout traduit dans les **10 langues**.

---

## <img src="https://flagcdn.com/24x18/es.png" width="22" alt="ES" /> Novedades en v1.2.1

- **Cooperativo Wi-Fi LAN Drop-In en partida** (el anfitrión puede empezar solo y los amigos se unen en 1 toque) + **apodo LAN personalizable** y menú Coop más espaciado.
- **Límites de FPS dinámicos según los Hz reales de la pantalla** (`60 / 90 / 120 / 144 / 165 Hz`) con deslizador personalizado condicional.
- **`LSFG Flow Scale` (`50% / 65% / 75% / 100%`)** para reducir temperatura GPU, **botón «Restablecer gráficos» en 1 toque**, **textos armonizados** y **bloqueo del scroll al mover sliders** (10 idiomas).
