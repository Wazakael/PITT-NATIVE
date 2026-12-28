# ✅ Release & Push Security Checklist — P.I.T.T NATIVE

> **À vérifier OBLIGATOIREMENT avant CHAQUE `git push`, fusion de Pull Request ou publication de release GitHub.**

## 1. Vérification Git avant `commit` / `push`
- [ ] Vérifier avec `git status` qu'**aucun fichier du SDK EOS** (`addons/epic-online-services-godot/`, `*.so`, `*.dll`, `*.a`, `*.dylib`, `*.aar`, `*.jar`, `*EOSSDK*`) ni aucun **`eos_config.json`** réel (ou `eos_secrets.gd`, `.env`, `export_presets.cfg`, `*.keystore`) n'est suivi ou sur le point d'être commité.
- [ ] Vérifier qu'**aucune clé `ClientSecret` ni aucun identifiant privé** (`ProductId`, `SandboxId`, `DeploymentId`, `ClientId`, `ClientSecret`, `EncryptionKey`) n'apparaît dans les nouveaux commits, diffs ou Pull Requests :
  ```powershell
  git diff --cached | Select-String -Pattern "client_secret|encryption_key|EOSSDK"
  ```
- [ ] Confirmer que seul le fichier modèle **`eos_config.example.json`** (avec valeurs factices `YOUR_EPIC_*`) est suivi par Git.
- [ ] Confirmer qu'aucun asset propriétaire de *Project P.I.T.T.* ni aucun binaire `Lossless.dll` n'est suivi par Git.

## 2. Préparation d'une build compilée (Release APK / Exécutable)
- [ ] Pour la build compilée de la release (APK / exécutable) : confirmer que les bibliothèques EOS (`addons/epic-online-services-godot/`), la configuration de production (`eos_config.json`) et la clé de signature (`wazakael.keystore`) sont bien présentes **uniquement en local** au moment de l'export, sans rien pousser sur le dépôt Git.
- [ ] Vérifier que `include_filter="eos_config.json"` est bien présent dans `export_presets.cfg` en local afin que le fichier soit embarqué dans l'APK de production.
- [ ] Calculer le **SHA-256** de l'APK final et le reporter dans la section `🔒 APK Integrity & VirusTotal` de la release GitHub.

## 3. Revue des contributions externes (Pull Requests)
- [ ] Relire attentivement toutes les modifications **réseau / multijoueur / EOS / mise à jour OTA** issues de contributions externes avant de les merger sur `main`.
- [ ] S'assurer qu'aucune PR n'introduit de binaires compilés, de clés en dur, de redirections d'URL de mise à jour non autorisées ou de contournements du filtre `TextSanitizer`.
