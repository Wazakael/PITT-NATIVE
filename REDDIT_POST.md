# [Release] P.I.T.T NATIVE v1.0.0 — Unofficial Native Android ARM64 Vulkan Port of Project P.I.T.T. (with Standalone LSFG 3.1 NO ADB, Qualcomm SGSR v1/v2, Touch Controls & Wi-Fi LAN Co-op!)

Hey everyone! I'm **Wazakael**, and I'm excited to share **P.I.T.T NATIVE v1.0.0**, an unofficial **100% native Android (ARM64 Vulkan)** port & launcher for *Project P.I.T.T.* running on a custom-compiled Godot `4.7.2-stable` engine (no PC emulator / no Wine / no Box64).

> **Important Legal Note:** The APK contains **ZERO copyrighted game assets** and **ZERO `Lossless.dll`**. You must own a legal Steam copy of *Project P.I.T.T.* (imported as `.zip` or `.rar` on first launch) and a legal Steam copy of *Lossless Scaling* (`Lossless.dll`) if you want to enable Frame Generation.

### What's inside v1.0.0?
- **Standalone Lossless Scaling Frame Generation (`LSFG 3.1` — `x2 / x3 / x4`) with ZERO ADB & ZERO Root**:
  - Custom `volk.c` Vulkan loader patch that chains `libVkLayer_LS_frame_generation.so` (`lsfg-vk`) directly inside Godot's Vulkan initialization, with safe swapchain draining on Home/Resume.
  - Just pick your own `Lossless.dll` in **Settings → PostProcess → Frame Generation (LSFG)**, choose `x2/x3/x4`, and tap **"Restart Now"**.
- **Full Mobile Upscaling Suite**: **Qualcomm SGSR v1** (spatial Adreno shader), **Qualcomm SGSR v2** (temporal 2-pass Vulkan compute shader), **AMD FSR 1.0**, and **AMD FSR 2.2** — all unified on one page with quality presets + `33%–100%` render scale slider.
- **Custom FPS Limit (`20–144 FPS`)**: Lock your exact native base FPS for LSFG (e.g., `60 → 120 FPS` in `x2`, `40 → 120 FPS` in `x3`, `45 → 90 FPS` in `x2`).
- **Mode Potato (CPU)**: Specially tuned for entry-level Android phones (`30 Hz` physics + aggressive mesh LOD).
- **Retro Touch Controls + Auto-Switch Gamepad**: Industrial yellow/dark-grey touch UI matching the game's aesthetic (tap = grab, double-tap = throw, right-half camera, hold-drag Sprint, unlock-gated buttons, contextual object rotation/distance, dedicated `X BACK` in Upgrade Terminal) that auto-hides the instant you press a USB-C / Bluetooth controller button.
- **Interactive Performance HUD**: Drag anywhere on screen, short-tap to switch **Inline ↔ Compact**, shows real-time FPS (+ LSFG native/generated), CPU temp / thermal load, and Battery `%` & `°C`.
- **True 20:9 Edge-to-Edge Fullscreen** ("Fill Screen" live toggle), **Local Wi-Fi (LAN) Co-op**, **`.zip` & `.rar` (RAR4/RAR5)** installer with original launcher music, and **10 languages**.

### Download & Source Code
- **GitHub Repository & APK Release (v1.0.0)**: `https://github.com/Wazakael/PITT-NATIVE`
- **APK SHA-256**: `11EA8B6D29437CF49E3A00E4890466CF85C0CA3B975F364AD0AECB7F0CB33D05`
- **VirusTotal Scan**: https://www.virustotal.com/gui/file/11ea8b6d29437cf49e3a00e4890466cf85c0ca3b975f364ad0aecb7f0cb33d05

Tested on Snapdragon 8 Elite Gen 5 (Adreno 840, 2688×1216 20:9, Android 16) — running buttery smooth at 120+ FPS with LSFG 3.1! Feedback and device reports on other Snapdragon / Mali / Exynos phones are super welcome!
