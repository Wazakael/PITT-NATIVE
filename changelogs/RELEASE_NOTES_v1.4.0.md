<img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> **English** | <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> **Français** | <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> **Español**

> 🚀 **Milestone Release `v1.4.0`** — Clean, stable base! Existing players on `v1.3.5`–`v1.3.10` receive this update automatically via the **`10.20 MB` `.pck` hot-patch** (zero Android confirmation, instant RAM cache reload). New players (or `< 1.3.5` installs) get `PITT_NATIVE_v1.4.0.apk`.

---

## <img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> What's New in v1.4.0

- ⚙️ **Cleaner Reorganized Options**:
  - Removed the duplicate **Language** dropdown from *General* (already directly accessible in the main *Options* menu).
  - Grouped all **Touch & Ergonomics** controls together inside **Accessibility**: Touch Controls Mode, Edit Touch Layout, Touch Camera Sensitivity, Invert Touch Y-Axis, Touch Haptics, Touch Labels, and **Flip Screen 180°**.
  - Added **Last Backup Date & Time** display right beneath *Export / Restore Save* in *General*.
- 🌐 **Redesigned Coop Browser HUD**: Cleaner, larger pixel typography (`PublicPixel`), less visual clutter, crisp dark/gold game cards (`Name • X/4 • Status` + padlock icon), Android keyboard **Enter** validation, and instant `"..."` anti-double-tap connection feedback.
- 👥 **Redesigned In-Game `Pause → Players` Menu**: Larger, cleaner header (`Room • X/4 • Code`), bigger voice controls, larger player cards, and a live **color-coded Ping quality dot** (`●` green `< 60 ms`, yellow `60–120 ms`, red `> 120 ms`).
- 🎯 **Upgraded `THROW` Touch Button (`96×96` Diagonal)**: Slightly larger and positioned ergonomically along the diagonal thumb arc above `ROT` / upper-left of `DIST`.
- 📱 **Android Notch & Rounded-Corner Safe Area**: Both Touch Controls and the Performance HUD now automatically respect `DisplayServer.get_display_safe_area()`.
- 💡 **GPU / Thermal Optimization (Light & Shadow Distance Fade)**: Enabled automatic shadow distance fade (`22–28 m`) on Android `OmniLight3D` / `SpotLight3D` lights and trimmed secondary decorative shadows in the Main Menu (`21 → 3` hero lights) to keep phones cooler while browsing Coop.

---

## <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> Nouveautés v1.4.0

- ⚙️ **Menu Options Réorganisé & Plus Propre** :
  - Retrait du doublon **Langue** dans *Général* (déjà accessible directement dans le menu *Options*).
  - Regroupement dans **Accessibilité** de tous les réglages tactiles & ergonomie : **Contrôles tactiles (+ Éditeur)**, **Sensibilité caméra tactile**, **Inverser axe tactile**, **Vibrations tactiles**, **Textes boutons** et **Inverser l'écran 180°**.
  - Affichage de la **date du dernier backup** juste sous *Sauvegarder / Restaurer* dans *Général*.
- 🌐 **Refonte du HUD Coop (Navigateur de parties)** : Police pixel plus grande et plus lisible, moins de texte superflu, cartes de parties claires (`Nom • X/4 • Statut` + cadenas), validation directe avec la touche **Entrée** du clavier Android et feedback immédiat anti-double-clic à la connexion.
- 👥 **Refonte du menu en jeu `Pause → Joueurs`** : Police et boutons agrandis, en-tête épuré, cartes joueurs très lisibles et **pastille couleur de qualité réseau** sur le ping (`●` vert `< 60 ms`, jaune `60–120 ms`, rouge `> 120 ms`).
- 🎯 **Bouton Tactile `JETER` Agrandi (`96×96`) & Recalé en Diagonale** : Plus naturel sous le pouce au-dessus de `ROT` / à gauche de `DIST`.
- 📱 **Respect Automatique de l'Encoche / Coins Arrondis (`Safe Area`)** : Les boutons tactiles et la barre de perf s'adaptent automatiquement aux encoches et poinçons caméra Android.
- 💡 **Optimisation GPU & Chauffe (Lumières & Ombres)** : Fondu automatique des ombres lointaines (`22–28 m`) sur Android et allègement des 21 lumières d'ombres du menu principal (`21 → 3` lumières clés) pour garder le téléphone frais dans les menus Coop.

---

## <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> Novedades v1.4.0

- ⚙️ **Opciones Reorganizadas**: Eliminado el duplicado de Idioma en *General*, todos los controles táctiles + **Invertir pantalla 180°** agrupados en **Accesibilidad**, y fecha del último backup visible en *General*.
- 🌐 **HUD Coop y Menú `Pausa → Jugadores` Rediseñados**: Tipografía más grande y limpia, tarjetas de partidas claras con validación con tecla Enter y punto de color en el ping (`●` verde/amarillo/rojo).
- 🎯 **Botón `LANZAR` (`96×96`) en Diagonal + Safe Area Android**: Mejor ergonomía táctil y respeto automático de muescas/cámaras.
- 💡 **Optimización de Sombras y Luces en Android**: Fundido de sombras lejanas (`22–28 m`) y reducción de luces con sombra en el menú principal para reducir temperatura y mejorar FPS.

---

## 🔒 APK Integrity & VirusTotal

- **Full APK (New Installs)**: `PITT_NATIVE_v1.4.0.apk` (`118.44 MB` / `124,194,301` bytes)
  - **SHA-256**: `21f44208dfc54b7fa53f75336f29a1b9e0d6cb62d3b5fdc450a56daae9b0feff`
  - **VirusTotal**: https://www.virustotal.com/gui/file/21f44208dfc54b7fa53f75336f29a1b9e0d6cb62d3b5fdc450a56daae9b0feff
  - **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Automatic Hot-Patch (Existing `v1.3.5`–`v1.3.10` Players)**: `PITT_PATCH_v1.4.0.pck` (`10.20 MB` / `10,694,112` bytes — zero-asset script/UI patch, zero EOS secrets)
  - `PATCH_SHA256=1b345f7051b68dfb6baf43385b5bbd87ad17b7842f6f7b68fd9ba0c6d9e0b238`
  - `MIN_APK_VERSION=1.3.5`
