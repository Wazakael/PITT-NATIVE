<img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> **English** | <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> **Français** | <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> **Español**

> ⚡ **Automatic `.pck` Hot-Patch (`10.19 MB`)** — Players on `v1.3.5` receive this update directly inside the game with **zero Android confirmation** and **instant auto-restart**!

---

## <img src="https://flagcdn.com/24x18/gb.png" alt="EN" width="24" height="18"> What's New in v1.3.6

- 👥 **Pause → `Players` Submenu Fixed & Styled Like Native P.I.T.T. HUD**: Fixed the `custom_maximum_size` Godot 4.7 clamp that hid the players panel behind the Back button (`Vector2(-1, -1)` unlimited). All players, voice controls (Voice Mode, Mic Mute, PTT Key, Mic Selector), and per-player controls (**Mute**, **Volume**, **Kick**, **Block**) are now displayed inside crisp dark/gold P.I.T.T. pixel-art cards using `PublicPixel`.
- 📱 **Responsive Layout for All Phones & Tablets**: Switched both the Pause → `Players` page and the Coop server browser to proportional screen anchors (`HFlowContainer` + auto-scaled pixel font sizes) so nothing overlaps or clips on compact phones, tall 20:9 phones, or 4:3 / 16:10 tablets.
- 🌍 **Full 10-Language Controls**: Translated **Kick**, **Block**, **Confirm?**, **Mute**, **Unmute**, and **[MIC]** badges across all 10 game languages.
- 🛡️ **Clean Exit Crash Fix (Snapdragon 8 Elite / Android)**: Added graceful network/EOS teardown (`Net.leave()` + EOS session cleanup + frame drain) before `get_tree().quit()` from both Main Menu and Pause Menu to prevent Android "has stopped working" crashes on exit.

---

## <img src="https://flagcdn.com/24x18/fr.png" alt="FR" width="24" height="18"> Nouveautés v1.3.6

- 👥 **Menu Pause → `Joueurs` Réparé & Habillé au Style Natif P.I.T.T.** : Correction de la limite `custom_maximum_size` de Godot 4.7 qui masquait le panneau joueurs derrière le bouton Retour (`Vector2(-1, -1)` illimité). La liste des joueurs, les réglages vocaux (Mode vocal, Mute micro, Bouton PTT, Sélecteur de micro) et les actions par joueur (**Muet**, **Volume**, **Virer**, **Bloquer**) s'affichent maintenant dans de vraies cartes sombres/dorées en police pixel `PublicPixel`.
- 📱 **HUD Adaptatif pour Tous Téléphones & Tablettes** : Passage du sous-menu Pause → `Joueurs` et du navigateur de serveurs Coop en ancrages proportionnels (`HFlowContainer` + taille de police adaptée à la largeur d'écran) pour qu'aucun élément ne gêne ni ne déborde sur téléphone compact, grand écran 20:9 ou tablette.
- 🌍 **Boutons 100 % Traduits (10 Langues)** : Traduction complète de **Virer**, **Bloquer**, **Confirmer?**, **Muet**, **Activer** et **[VOIX]** dans les 10 langues du jeu.
- 🛡️ **Correction des Crashs en Quittant le Jeu (Snapdragon 8 Elite / Android)** : Fermeture propre du réseau et de la session EOS (`Net.leave()` + nettoyage vocal/lobby) avant `get_tree().quit()` depuis le Menu Principal et le Menu Pause pour éviter le message « P.I.T.T NATIVE a cessé de fonctionner » à la fermeture.

---

## <img src="https://flagcdn.com/24x18/es.png" alt="ES" width="24" height="18"> Novedades v1.3.6

- 👥 **Submenú Pausa → `Jugadores` Reparado con Estilo Nativo P.I.T.T.**: Corregido el límite `custom_maximum_size` de Godot 4.7 que ocultaba el panel de jugadores. Ahora todos los jugadores, controles de voz y botones (**Silenciar**, **Volumen**, **Expulsar**, **Bloquear**) aparecen en tarjetas pixel-art oscuras/doradas con fuente `PublicPixel`.
- 📱 **Diseño Adaptable a Todos los Teléfonos y Tabletas**: Anclajes proporcionales y tamaño de fuente adaptable tanto en Pausa → `Jugadores` como en el navegador de partidas Coop.
- 🌍 **Controles Traducidos en 10 Idiomas**: Traducción completa de **Expulsar**, **Bloquear**, **¿Confirmar?**, **Silenciar**, **Activar** y **[VOZ]**.
- 🛡️ **Corrección de Cierres al Salir del Juego (Android)**: Cierre limpio de red y sesión EOS antes de `get_tree().quit()` para evitar bloqueos al salir.

---

## 🔒 APK Integrity & VirusTotal

- **Full APK (New Installs)**: `PITT_NATIVE_v1.3.6.apk` (`118.43 MB` / `124,180,693` bytes)
  - **SHA-256**: `a6f8c5b5a0fd711dfb571647ac2f254374e8586919155b619bf6a4b7cb8631d2`
  - **VirusTotal**: https://www.virustotal.com/gui/file/a6f8c5b5a0fd711dfb571647ac2f254374e8586919155b619bf6a4b7cb8631d2
  - **APK Signing Certificate (`CN=Wazakael`) SHA-256**: `3b9b4b8c33224204ebb6be5acab96a09c883d4d132f0af5839ae916f73b90ec1`
- **Automatic Hot-Patch (Existing `v1.3.5` Players)**: `PITT_PATCH_v1.3.6.pck` (`10.19 MB` / `10,680,784` bytes — zero-asset script/UI patch, zero EOS secrets)
  - `PATCH_SHA256=c07972d8241dfa9f398cca32940df42cc2e1b43c61eefffc3c6377e42e88a4ec`
