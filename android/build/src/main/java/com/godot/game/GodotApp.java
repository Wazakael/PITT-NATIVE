/**************************************************************************/
/*  GodotApp.java                                                         */
/**************************************************************************/
/*                         This file is part of:                          */
/*                             GODOT ENGINE                               */
/*                        https://godotengine.org                         */
/**************************************************************************/
/* Copyright (c) 2014-present Godot Engine contributors (see AUTHORS.md). */
/* Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.                  */
/*                                                                        */
/* Permission is hereby granted, free of charge, to any person obtaining  */
/* a copy of this software and associated documentation files (the        */
/* "Software"), to deal in the Software without restriction, including    */
/* without limitation the rights to use, copy, modify, merge, publish,    */
/* distribute, sublicense, and/or sell copies of the Software, and to     */
/* permit persons to whom the Software is furnished to do so, subject to  */
/* the following conditions:                                              */
/*                                                                        */
/* The above copyright notice and this permission notice shall be         */
/* included in all copies or substantial portions of the Software.        */
/*                                                                        */
/* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,        */
/* EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF     */
/* MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. */
/* IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY   */
/* CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,   */
/* TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE      */
/* SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.                 */
/**************************************************************************/

package com.godot.game;

import org.godotengine.godot.Godot;
import org.godotengine.godot.GodotActivity;

import android.app.Activity;
import android.app.ActivityManager;
import android.app.ApplicationExitInfo;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.net.Uri;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Bundle;
import android.os.Debug;
import android.os.Environment;
import android.os.Handler;
import android.os.HardwarePropertiesManager;
import android.os.Looper;
import android.os.PowerManager;
import android.provider.DocumentsContract;
import android.provider.MediaStore;
import android.provider.Settings;
import android.system.Os;
import android.util.Log;

import androidx.core.content.FileProvider;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.BufferedReader;
import java.io.File;
import java.net.HttpURLConnection;
import java.net.URL;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.PrintWriter;
import java.io.RandomAccessFile;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

import net.sf.sevenzipjbinding.IInArchive;
import net.sf.sevenzipjbinding.SevenZip;
import net.sf.sevenzipjbinding.impl.RandomAccessFileInStream;
import net.sf.sevenzipjbinding.simple.ISimpleInArchive;
import net.sf.sevenzipjbinding.simple.ISimpleInArchiveItem;

import androidx.activity.EdgeToEdge;
import androidx.core.splashscreen.SplashScreen;

/**
 * Template activity for Godot Android builds.
 * Feel free to extend and modify this class for your custom logic.
 */
public class GodotApp extends GodotActivity {
	static {
		// .NET libraries.
		if (BuildConfig.FLAVOR.equals("mono")) {
			try {
				Log.v("GODOT", "Loading System.Security.Cryptography.Native.Android library");
				System.loadLibrary("System.Security.Cryptography.Native.Android");
			} catch (UnsatisfiedLinkError e) {
				Log.e("GODOT", "Unable to load System.Security.Cryptography.Native.Android library");
			}
		}
	}

	private final Runnable updateWindowAppearance = () -> {
		Godot godot = getGodot();
		if (godot != null) {
			godot.enableImmersiveMode(godot.isInImmersiveMode(), true);
			godot.enableEdgeToEdge(godot.isInEdgeToEdgeMode(), true);
			godot.setSystemBarsAppearance();
		}
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && getWindow() != null) {
			try {
				android.view.WindowManager.LayoutParams lp = getWindow().getAttributes();
				lp.layoutInDisplayCutoutMode = (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
					? android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS
					: android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
				getWindow().setAttributes(lp);
			} catch (Throwable ignored) {}
		}
		writeDisplayInsetsSnapshot();
	};

	private void writeDisplayInsetsSnapshot() {
		try {
			if (getWindow() == null || getWindow().getDecorView() == null) return;
			android.view.View decor = getWindow().getDecorView();
			int w = decor.getWidth();
			int h = decor.getHeight();
			int cutL = 0, cutT = 0, cutR = 0, cutB = 0;
			int cTL = 0, cTR = 0, cBL = 0, cBR = 0;
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
				android.view.WindowInsets ins = decor.getRootWindowInsets();
				if (ins != null) {
					if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
						android.view.DisplayCutout dc = ins.getDisplayCutout();
						if (dc != null) {
							cutL = dc.getSafeInsetLeft();
							cutT = dc.getSafeInsetTop();
							cutR = dc.getSafeInsetRight();
							cutB = dc.getSafeInsetBottom();
						}
					}
					if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
						android.view.RoundedCorner rc;
						rc = ins.getRoundedCorner(android.view.RoundedCorner.POSITION_TOP_LEFT);
						if (rc != null) cTL = rc.getRadius();
						rc = ins.getRoundedCorner(android.view.RoundedCorner.POSITION_TOP_RIGHT);
						if (rc != null) cTR = rc.getRadius();
						rc = ins.getRoundedCorner(android.view.RoundedCorner.POSITION_BOTTOM_LEFT);
						if (rc != null) cBL = rc.getRadius();
						rc = ins.getRoundedCorner(android.view.RoundedCorner.POSITION_BOTTOM_RIGHT);
						if (rc != null) cBR = rc.getRadius();
					}
				}
			}
			File out = new File(getFilesDir(), "pitt_display_insets.txt");
			StringBuilder sb = new StringBuilder();
			sb.append("win_w=").append(w).append('\n');
			sb.append("win_h=").append(h).append('\n');
			sb.append("cut_l=").append(cutL).append('\n');
			sb.append("cut_t=").append(cutT).append('\n');
			sb.append("cut_r=").append(cutR).append('\n');
			sb.append("cut_b=").append(cutB).append('\n');
			sb.append("c_tl=").append(cTL).append('\n');
			sb.append("c_tr=").append(cTR).append('\n');
			sb.append("c_bl=").append(cBL).append('\n');
			sb.append("c_br=").append(cBR).append('\n');
			try (FileWriter fw = new FileWriter(out)) {
				fw.write(sb.toString());
			}
		} catch (Throwable ignored) {}
	}

	private boolean isLegacyMaliOrPowerVrDevice() {
		try {
			StringBuilder sb = new StringBuilder();
			if (Build.HARDWARE != null) sb.append(Build.HARDWARE).append(' ');
			if (Build.BOARD != null) sb.append(Build.BOARD).append(' ');
			if (Build.DEVICE != null) sb.append(Build.DEVICE).append(' ');
			if (Build.MODEL != null) sb.append(Build.MODEL).append(' ');
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && Build.SOC_MODEL != null) {
				sb.append(Build.SOC_MODEL).append(' ');
			}
			try (BufferedReader br = new BufferedReader(new FileReader("/proc/cpuinfo"))) {
				String l;
				int lines = 0;
				while ((l = br.readLine()) != null && lines < 60) {
					lines++;
					if (l.toLowerCase().contains("hardware") || l.toLowerCase().contains("mt67") || l.toLowerCase().contains("mt68")) {
						sb.append(l).append(' ');
					}
				}
			} catch (Throwable ignored) {}
			String info = sb.toString().toLowerCase();
			// MediaTek Helio G-series (e.g. POCO M4 Pro 4G MT6781 / Helio G96 Mali-G57, G99, G85, G88),
			// Dimensity 700/720/800/900 (Mali-G57/G68), Unisoc, low-end Exynos
			String[] legacyKeys = {
				"mt6781", "mt6789", "mt6785", "mt6768", "mt6769", "mt6765", "mt6771", "mt6779",
				"mt6833", "mt6853", "mt6873", "mt6877",
				"helio", "fleur", "miel", "2201117pg", "2201117pi",
				"exynos850", "exynos1280", "exynos1330", "ums9230", "sc9863"
			};
			for (String k : legacyKeys) {
				if (info.contains(k)) return true;
			}
		} catch (Throwable ignored) {}
		return false;
	}

	private String readGpuCompatMode() {
		try {
			File cfg = new File(getFilesDir(), "gpu_compat.cfg");
			if (!cfg.exists()) return "auto";
			try (BufferedReader br = new BufferedReader(new FileReader(cfg))) {
				String l;
				while ((l = br.readLine()) != null) {
					l = l.trim();
					if (l.startsWith("mode=")) {
						return l.substring("mode=".length()).trim().toLowerCase();
					}
				}
			}
		} catch (Throwable ignored) {}
		return "auto";
	}

	private boolean shouldUseOpenGlCompat() {
		String m = readGpuCompatMode();
		if (m.equals("opengl3")) return true;
		if (m.equals("vulkan")) return false;
		return isLegacyMaliOrPowerVrDevice();
	}

	@Override
	public List<String> getCommandLine() {
		List<String> base = super.getCommandLine();
		List<String> args = (base != null) ? new ArrayList<>(base) : new ArrayList<>();
		if (shouldUseOpenGlCompat()) {
			args.add("--rendering-driver");
			args.add("opengl3");
			Log.i("PITT_GPU", "Legacy Mali/PowerVR detected -> forcing OpenGL ES 3 compatibility renderer");
		}
		return args;
	}

	private void configureLsfgIfEnabled() {
		if (shouldUseOpenGlCompat()) {
			Log.i("PITT_LSFG", "LSFG skipped: OpenGL ES 3 compatibility renderer active");
			return;
		}
		try {
			File cfg = new File(getFilesDir(), "lsfg_settings.cfg");
			if (!cfg.exists()) {
				return;
			}
			int multiplier = 0;
			float flowScale = 0.75f;
			int perfMode = 1;
			try (BufferedReader br = new BufferedReader(new FileReader(cfg))) {
				String line;
				while ((line = br.readLine()) != null) {
					line = line.trim();
					if (line.startsWith("multiplier=")) {
						multiplier = Integer.parseInt(line.substring("multiplier=".length()).trim());
					} else if (line.startsWith("flow_scale=")) {
						flowScale = Float.parseFloat(line.substring("flow_scale=".length()).trim());
					} else if (line.startsWith("performance_mode=")) {
						perfMode = Integer.parseInt(line.substring("performance_mode=".length()).trim());
					}
				}
			}
			if (multiplier < 2 || multiplier > 4) {
				Log.i("PITT_LSFG", "LSFG disabled (multiplier=" + multiplier + ")");
				return;
			}

			File lsfgDir = new File(getFilesDir(), "lsfg");
			if (!lsfgDir.exists()) {
				lsfgDir.mkdirs();
			}

			// User-supplied Lossless.dll ONLY (never bundled in APK!)
			File dllFile = new File(lsfgDir, "Lossless.dll");
			if (!dllFile.exists() || dllFile.length() < 500000) {
				Log.i("PITT_LSFG", "LSFG skipped: user Lossless.dll not imported yet");
				return;
			}

			File volkStatusFile = new File(getFilesDir(), "pitt_lsfg_volk.txt");
			if (volkStatusFile.exists()) volkStatusFile.delete();

			// Write Vulkan explicit layer manifest pointing to nativeLibraryDir/libVkLayer_LS_frame_generation.so
			String soPath = getApplicationInfo().nativeLibraryDir + "/libVkLayer_LS_frame_generation.so";
			File jsonFile = new File(lsfgDir, "VkLayer_LS_frame_generation.json");
			String json = "{\n"
				+ "  \"file_format_version\": \"1.0.0\",\n"
				+ "  \"layer\": {\n"
				+ "    \"name\": \"VK_LAYER_LS_frame_generation\",\n"
				+ "    \"type\": \"GLOBAL\",\n"
				+ "    \"api_version\": \"1.4.313\",\n"
				+ "    \"implementation_version\": \"1\",\n"
				+ "    \"library_path\": \"" + soPath + "\",\n"
				+ "    \"description\": \"Lossless Scaling Frame Generation (Android)\",\n"
				+ "    \"functions\": {\n"
				+ "      \"vkGetInstanceProcAddr\": \"layer_vkGetInstanceProcAddr\",\n"
				+ "      \"vkGetDeviceProcAddr\": \"layer_vkGetDeviceProcAddr\"\n"
				+ "    }\n"
				+ "  }\n"
				+ "}\n";
			try (FileWriter fw = new FileWriter(jsonFile)) {
				fw.write(json);
			}

			// Write lsfg-vk config.toml (supported by lsfg-vk v1.x+) in addition to env vars
			File tomlFile = new File(lsfgDir, "lsfg_config.toml");
			String toml = "version = 1\n\n"
				+ "[global]\n"
				+ "dll = \"" + dllFile.getAbsolutePath() + "\"\n\n"
				+ "[[game]]\n"
				+ "exe = \"com.froke.projectpitt\"\n"
				+ "multiplier = " + multiplier + "\n"
				+ "flow_scale = " + flowScale + "\n"
				+ "performance_mode = " + (perfMode != 0 ? "true" : "false") + "\n"
				+ "experimental_present_mode = \"mailbox\"\n";
			try (FileWriter fw = new FileWriter(tomlFile)) {
				fw.write(toml);
			}

			// Export environment variables BEFORE Godot loads Vulkan
			Os.setenv("PITT_LSFG_SO_PATH", soPath, true);
			Os.setenv("PITT_LSFG_STATUS_FILE", volkStatusFile.getAbsolutePath(), true);
			Os.setenv("VK_LAYER_PATH", lsfgDir.getAbsolutePath(), true);
			Os.setenv("VK_ADD_LAYER_PATH", lsfgDir.getAbsolutePath(), true);
			Os.setenv("VK_INSTANCE_LAYERS", "VK_LAYER_LS_frame_generation", true);
			Os.setenv("ENABLE_LSFG_VK", "1", true);
			Os.setenv("LSFG_CONFIG", tomlFile.getAbsolutePath(), true);
			Os.setenv("LSFG_PROCESS", "com.froke.projectpitt", true);
			Os.setenv("LSFG_DLL_PATH", dllFile.getAbsolutePath(), true);
			Os.setenv("LSFG_MULTIPLIER", String.valueOf(multiplier), true);
			Os.setenv("LSFG_FLOW_SCALE", String.valueOf(flowScale), true);
			Os.setenv("LSFG_PERFORMANCE_MODE", String.valueOf(perfMode), true);
			Os.setenv("LSFG_EXPERIMENTAL_PRESENT_MODE", "mailbox", true);
			Log.i("PITT_LSFG", "LSFG-VK enabled: x" + multiplier + " dll=" + dllFile.getAbsolutePath());
		} catch (Throwable t) {
			Log.e("PITT_LSFG", "LSFG init failed (falling back cleanly to native Vulkan): " + t.getMessage());
		}
	}

	private void requestHighestRefreshRate() {
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
			return;
		}
		try {
			android.view.Display display = (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R)
				? getDisplay()
				: getWindowManager().getDefaultDisplay();
			if (display == null) {
				return;
			}
			android.view.Display.Mode[] modes = display.getSupportedModes();
			android.view.Display.Mode best = null;
			for (android.view.Display.Mode m : modes) {
				if (best == null || m.getRefreshRate() > best.getRefreshRate()) {
					best = m;
				}
			}
			if (best != null && getWindow() != null) {
				android.view.WindowManager.LayoutParams lp = getWindow().getAttributes();
				lp.preferredDisplayModeId = best.getModeId();
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
					lp.preferredRefreshRate = best.getRefreshRate();
				}
				getWindow().setAttributes(lp);
				Log.i("PITT_DISPLAY", "Requested highest refresh rate: " + best.getRefreshRate() + " Hz");
			}
		} catch (Throwable ignored) {}
	}

	@Override
	public void onCreate(Bundle savedInstanceState) {
		configureLsfgIfEnabled();
		setupCrashAndFreezeWatchdog();
		ensureGameDownloadsFoldersAsync();
		SplashScreen splashScreen = SplashScreen.installSplashScreen(this);
		EdgeToEdge.enable(this);
		super.onCreate(savedInstanceState);
		requestHighestRefreshRate();

		Godot godot = getGodot();
		if (godot != null && godot.getDisableGodotSplash()) {
			splashScreen.setKeepOnScreenCondition(() -> godot.getRunStatus() != Godot.RunStatus.STARTED);
		}
	}

	// =========================================================================
	// v1.5.7: NATIVE FREEZE / CRASH WATCHDOG -> Download/PITT_NATIVE_Backups/Crash_Reports/
	// =========================================================================
	private volatile boolean activityResumed = false;
	private volatile boolean watchdogStarted = false;
	private volatile boolean freezeDumpedThisHang = false;
	private volatile long resumeTimestampMs = 0L;

	private void setupCrashAndFreezeWatchdog() {
		// 1. Uncaught Java Exception handler
		final Thread.UncaughtExceptionHandler prevHandler = Thread.getDefaultUncaughtExceptionHandler();
		Thread.setDefaultUncaughtExceptionHandler((thread, throwable) -> {
			try {
				StringWriter sw = new StringWriter();
				throwable.printStackTrace(new PrintWriter(sw));
				exportCrashReport("JAVA_EXCEPTION", "Thread: " + thread.getName() + "\n" + sw.toString());
			} catch (Throwable ignored) {}
			if (prevHandler != null) {
				prevHandler.uncaughtException(thread, throwable);
			}
		});

		// 2. Check previous process exit reason (native SIGSEGV / SIGABRT / ANR / OOM on Android 11+)
		checkPreviousProcessExitReasonAsync();

		// 3. Live Freeze Watchdog daemon thread (detects 8s+ gameplay hang when Godot thread stalls)
		if (!watchdogStarted) {
			watchdogStarted = true;
			Thread wd = new Thread(() -> {
				long lastSeenMtime = 0L;
				long staleSinceMs = 0L;
				while (true) {
					try {
						Thread.sleep(2000L);
					} catch (InterruptedException ie) {
						break;
					}
					if (!activityResumed || zipExtractBusy || otaBusy) {
						staleSinceMs = 0L;
						freezeDumpedThisHang = false;
						continue;
					}
					long now = System.currentTimeMillis();
					// Give 12s grace period right after launch/resume
					if (now - resumeTimestampMs < 12000L) {
						staleSinceMs = 0L;
						continue;
					}
					File hb = new File(getFilesDir(), "pitt_heartbeat.txt");
					if (!hb.exists()) {
						continue;
					}
					long mtime = hb.lastModified();
					if (mtime != lastSeenMtime) {
						lastSeenMtime = mtime;
						staleSinceMs = 0L;
						freezeDumpedThisHang = false;
					} else {
						if (staleSinceMs == 0L) {
							staleSinceMs = now;
						}
						String hbText = readWholeFileSafe(hb, 1024);
						long timeoutMs = hbText.contains("loading=1") ? 30000L : 8000L;
						if (!freezeDumpedThisHang && (now - staleSinceMs) >= timeoutMs) {
							freezeDumpedThisHang = true;
							long stallSec = (now - staleSinceMs) / 1000L;
							Log.e("PITT_WATCHDOG", "Freeze detected (" + stallSec + "s without heartbeat) -> exporting crash report!");
							exportCrashReport("FREEZE_HANG", "No Godot heartbeat for " + stallSec + " seconds (timeout=" + (timeoutMs / 1000L) + "s)");
						}
					}
				}
			}, "PITT-FreezeWatchdog");
			wd.setDaemon(true);
			wd.start();
		}
	}

	private void checkPreviousProcessExitReasonAsync() {
		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
			return;
		}
		new Thread(() -> {
			try {
				ActivityManager am = (ActivityManager) getSystemService(Context.ACTIVITY_SERVICE);
				if (am == null) return;
				List<ApplicationExitInfo> reasons = am.getHistoricalProcessExitReasons(getPackageName(), 0, 1);
				if (reasons == null || reasons.isEmpty()) return;
				ApplicationExitInfo info = reasons.get(0);
				int r = info.getReason();
				String tag = null;
				if (r == ApplicationExitInfo.REASON_CRASH_NATIVE) tag = "PREV_NATIVE_CRASH";
				else if (r == ApplicationExitInfo.REASON_CRASH) tag = "PREV_JAVA_CRASH";
				else if (r == ApplicationExitInfo.REASON_ANR) tag = "PREV_ANR_FREEZE";
				else if (r == ApplicationExitInfo.REASON_LOW_MEMORY) tag = "PREV_OOM_LOW_MEM";
				else if (r == ApplicationExitInfo.REASON_SIGNALED) tag = "PREV_SIGNALED";
				if (tag == null) return;

				long exitTs = info.getTimestamp();
				File marker = new File(getFilesDir(), "pitt_last_exit_ts.txt");
				String prevTs = readLineFile(marker.getAbsolutePath());
				if (String.valueOf(exitTs).equals(prevTs)) {
					return; // Already exported this crash!
				}
				try (FileWriter fw = new FileWriter(marker)) {
					fw.write(String.valueOf(exitTs));
				}

				StringBuilder detail = new StringBuilder();
				detail.append("Exit Reason: ").append(tag).append(" (code=").append(r).append(", status=").append(info.getStatus()).append(")\n");
				detail.append("Exit Time: ").append(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date(exitTs))).append('\n');
				detail.append("Description: ").append(info.getDescription() != null ? info.getDescription() : "N/A").append('\n');
				detail.append("PSS / RSS: ").append(info.getPss() / 1024L).append(" MB / ").append(info.getRss() / 1024L).append(" MB\n");
				try (InputStream traceIs = info.getTraceInputStream()) {
					if (traceIs != null) {
						detail.append("\n--- NATIVE / ANR TRACE (first 16 KB) ---\n");
						byte[] buf = new byte[16384];
						int n = traceIs.read(buf);
						if (n > 0) {
							detail.append(new String(buf, 0, n, StandardCharsets.UTF_8));
						}
					}
				} catch (Throwable ignored) {}
				exportCrashReport(tag, detail.toString());
			} catch (Throwable t) {
				Log.w("PITT_WATCHDOG", "Previous exit check skipped: " + t.getMessage());
			}
		}, "PITT-PrevCrashCheck").start();
	}

	private String readWholeFileSafe(File f, int maxBytes) {
		if (f == null || !f.exists() || !f.canRead()) return "";
		try (InputStream is = new java.io.FileInputStream(f)) {
			byte[] buf = new byte[Math.min(maxBytes, (int) Math.max(1L, Math.min(f.length(), (long) maxBytes)))];
			int n = is.read(buf);
			return n > 0 ? new String(buf, 0, n, StandardCharsets.UTF_8) : "";
		} catch (Throwable ignored) {
			return "";
		}
	}

	private String collectRecentLogcat() {
		StringBuilder out = new StringBuilder();
		Process p = null;
		try {
			int pid = android.os.Process.myPid();
			p = new ProcessBuilder("logcat", "-d", "-v", "time", "-t", "250", "--pid=" + pid).redirectErrorStream(true).start();
			try (BufferedReader br = new BufferedReader(new InputStreamReader(p.getInputStream(), StandardCharsets.UTF_8))) {
				String line;
				int count = 0;
				while ((line = br.readLine()) != null && count < 260) {
					out.append(line).append('\n');
					count++;
				}
			}
		} catch (Throwable t) {
			out.append("(logcat unavailable: ").append(t.getMessage()).append(")\n");
		} finally {
			if (p != null) {
				try { p.destroy(); } catch (Throwable ignored) {}
			}
		}
		return out.toString();
	}

	private synchronized void exportCrashReport(String reason, String extraDetail) {
		try {
			String stamp = new SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(new Date());
			String fileName = "PITT_CRASH_" + stamp + "_" + reason + ".txt";

			String verName = "unknown";
			long verCode = 0;
			try {
				android.content.pm.PackageInfo pi = getPackageManager().getPackageInfo(getPackageName(), 0);
				verName = pi.versionName != null ? pi.versionName : "unknown";
				verCode = (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) ? pi.getLongVersionCode() : pi.versionCode;
			} catch (Throwable ignored) {}

			StringBuilder sb = new StringBuilder(32768);
			sb.append("=== P.I.T.T NATIVE AUTO CRASH / FREEZE REPORT ===\n");
			sb.append("Timestamp: ").append(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date())).append('\n');
			sb.append("Reason: ").append(reason).append('\n');
			sb.append("App Version: v").append(verName).append(" (code ").append(verCode).append(")\n");
			sb.append("Device: ").append(Build.MANUFACTURER).append(' ').append(Build.MODEL).append(" (").append(Build.DEVICE).append(" / ").append(Build.HARDWARE).append(")\n");
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && Build.SOC_MODEL != null) {
				sb.append("SoC: ").append(Build.SOC_MODEL).append('\n');
			}
			sb.append("Android: ").append(Build.VERSION.RELEASE).append(" (API ").append(Build.VERSION.SDK_INT).append(")\n");
			sb.append("Renderer Mode Config: ").append(readGpuCompatMode()).append(" (OpenGL3=").append(shouldUseOpenGlCompat()).append(")\n");

			// Memory snapshot
			try {
				ActivityManager am = (ActivityManager) getSystemService(Context.ACTIVITY_SERVICE);
				if (am != null) {
					ActivityManager.MemoryInfo mi = new ActivityManager.MemoryInfo();
					am.getMemoryInfo(mi);
					sb.append("System RAM Free: ").append(mi.availMem / (1024L * 1024L)).append(" MB / ").append(mi.totalMem / (1024L * 1024L)).append(" MB (lowMem=").append(mi.lowMemory).append(")\n");
				}
				sb.append("Native Heap Alloc: ").append(Debug.getNativeHeapAllocatedSize() / (1024L * 1024L)).append(" MB\n");
			} catch (Throwable ignored) {}

			sb.append("\n--- LAST GODOT HEARTBEAT ---\n");
			String hb = readWholeFileSafe(new File(getFilesDir(), "pitt_heartbeat.txt"), 2048);
			sb.append(hb.isEmpty() ? "(no heartbeat recorded yet)\n" : hb);
			if (!hb.endsWith("\n")) sb.append('\n');

			sb.append("\n--- LAST HARDWARE TELEMETRY ---\n");
			String tel = readWholeFileSafe(new File(getFilesDir(), "pitt_telemetry.txt"), 2048);
			sb.append(tel.isEmpty() ? "(no telemetry)\n" : tel);
			if (!tel.endsWith("\n")) sb.append('\n');

			if (extraDetail != null && !extraDetail.isEmpty()) {
				sb.append("\n--- DETAILS ---\n");
				sb.append(extraDetail).append('\n');
			}

			if ("FREEZE_HANG".equals(reason)) {
				sb.append("\n--- ALL THREAD STACK TRACES ---\n");
				try {
					for (Map.Entry<Thread, StackTraceElement[]> e : Thread.getAllStackTraces().entrySet()) {
						Thread th = e.getKey();
						sb.append("Thread [").append(th.getName()).append("] state=").append(th.getState()).append('\n');
						StackTraceElement[] st = e.getValue();
						for (int i = 0; i < Math.min(st.length, 20); i++) {
							sb.append("    at ").append(st[i].toString()).append('\n');
						}
					}
				} catch (Throwable ignored) {}
			}

			sb.append("\n--- RECENT LOGCAT (PID ").append(android.os.Process.myPid()).append(") ---\n");
			sb.append(collectRecentLogcat());
			sb.append("=================================================\n");

			byte[] data = sb.toString().getBytes(StandardCharsets.UTF_8);

			// 1. Write directly to Download/P.I.T.T NATIVE/Crash_Reports/ via MediaStore (zero permission prompt on Android 10+!)
			boolean savedDownloads = false;
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
				try {
					ContentValues cv = new ContentValues();
					cv.put(MediaStore.MediaColumns.DISPLAY_NAME, fileName);
					cv.put(MediaStore.MediaColumns.MIME_TYPE, "text/plain");
					cv.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/P.I.T.T NATIVE/Crash_Reports");
					Uri uri = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, cv);
					if (uri != null) {
						try (OutputStream os = getContentResolver().openOutputStream(uri)) {
							if (os != null) {
								os.write(data);
								os.flush();
								savedDownloads = true;
							}
						}
					}
				} catch (Throwable t) {
					Log.w("PITT_WATCHDOG", "MediaStore Downloads write failed: " + t.getMessage());
				}
			}
			if (!savedDownloads) {
				try {
					File dlDir = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "P.I.T.T NATIVE/Crash_Reports");
					if (!dlDir.exists()) dlDir.mkdirs();
					try (FileOutputStream fos = new FileOutputStream(new File(dlDir, fileName))) {
						fos.write(data);
						savedDownloads = true;
					}
				} catch (Throwable ignored) {}
			}

			// 2. Always keep a fallback copy inside app-external storage too
			try {
				File extBase = getExternalFilesDir(null);
				if (extBase != null) {
					File crDir = new File(extBase, "Crash_Reports");
					if (!crDir.exists()) crDir.mkdirs();
					try (FileOutputStream fos = new FileOutputStream(new File(crDir, fileName))) {
						fos.write(data);
					}
				}
			} catch (Throwable ignored) {}

			Log.i("PITT_WATCHDOG", "Crash report exported: " + fileName + " (downloads=" + savedDownloads + ", bytes=" + data.length + ")");
		} catch (Throwable t) {
			Log.e("PITT_WATCHDOG", "Failed to export crash report: " + t.getMessage());
		}
	}

	private final Handler telemetryHandler = new Handler(Looper.getMainLooper());
	private boolean telemetryRunning = false;
	private String cachedCpuZonePath = null;
	private boolean cpuZoneProbed = false;

	private final Runnable telemetryTick = new Runnable() {
		@Override
		public void run() {
			if (!telemetryRunning) {
				return;
			}
			writeTelemetrySnapshot();
			telemetryHandler.postDelayed(this, 1000);
		}
	};

	private void writeTelemetrySnapshot() {
		int batPct = -1;
		float batTemp = -1.0f;
		boolean batChg = false;
		float cpuTemp = -1.0f;
		int thermStatus = -1;
		float thermHeadroom = -1.0f;

		Context ctx = getApplicationContext();
		try {
			Intent batt = ctx.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
			if (batt != null) {
				int lvl = batt.getIntExtra(BatteryManager.EXTRA_LEVEL, -1);
				int scl = batt.getIntExtra(BatteryManager.EXTRA_SCALE, 100);
				if (lvl >= 0 && scl > 0) {
					batPct = (lvl * 100) / scl;
				}
				int tt = batt.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1);
				if (tt > 0) {
					batTemp = tt / 10.0f;
				}
				int st = batt.getIntExtra(BatteryManager.EXTRA_STATUS, -1);
				batChg = (st == BatteryManager.BATTERY_STATUS_CHARGING || st == BatteryManager.BATTERY_STATUS_FULL);
			}
		} catch (Throwable ignored) {}

		if (batPct < 0) {
			try {
				BatteryManager bm = (BatteryManager) ctx.getSystemService(Context.BATTERY_SERVICE);
				if (bm != null) {
					int cap = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY);
					if (cap >= 0 && cap <= 100) batPct = cap;
				}
			} catch (Throwable ignored) {}
		}

		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
			try {
				PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
				if (pm != null) {
					thermStatus = pm.getCurrentThermalStatus();
					if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
						float hr = pm.getThermalHeadroom(10);
						if (!Float.isNaN(hr) && hr >= 0.0f) {
							thermHeadroom = hr;
						}
					}
				}
			} catch (Throwable ignored) {}
		}

		// Try HardwarePropertiesManager -> sysfs thermal zones (Qualcomm/Nubia paths)
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
			try {
				HardwarePropertiesManager hpm = (HardwarePropertiesManager) ctx.getSystemService(Context.HARDWARE_PROPERTIES_SERVICE);
				if (hpm != null) {
					float[] ts = hpm.getDeviceTemperatures(HardwarePropertiesManager.DEVICE_TEMPERATURE_CPU, HardwarePropertiesManager.TEMPERATURE_CURRENT);
					if (ts != null) {
						for (float t : ts) {
							if (t != HardwarePropertiesManager.UNDEFINED_TEMPERATURE && t > cpuTemp) cpuTemp = t;
						}
					}
				}
			} catch (Throwable ignored) {}
		}

		if (cpuTemp <= 5.0f) {
			cpuTemp = readCpuTempSysfsDirect();
		}

		boolean lsfgLoaded = isLsfgLayerMapped();

		try {
			File out = new File(getFilesDir(), "pitt_telemetry.txt");
			StringBuilder sb = new StringBuilder();
			sb.append("bat_pct=").append(batPct).append('\n');
			sb.append("bat_temp=").append(batTemp).append('\n');
			sb.append("bat_chg=").append(batChg ? 1 : 0).append('\n');
			sb.append("cpu_temp=").append(cpuTemp).append('\n');
			sb.append("therm_status=").append(thermStatus).append('\n');
			sb.append("therm_headroom=").append(thermHeadroom).append('\n');
			sb.append("lsfg_loaded=").append(lsfgLoaded ? 1 : 0).append('\n');
			try (FileWriter fw = new FileWriter(out)) {
				fw.write(sb.toString());
			}
		} catch (Throwable ignored) {}
	}

	private boolean isLsfgLayerMapped() {
		try (BufferedReader br = new BufferedReader(new FileReader("/proc/self/maps"))) {
			String line;
			while ((line = br.readLine()) != null) {
				if (line.contains("libVkLayer_LS_frame_generation")) {
					return true;
				}
			}
		} catch (Throwable ignored) {}
		return false;
	}

	private float readCpuTempSysfsDirect() {
		if (!cpuZoneProbed) {
			cpuZoneProbed = true;
			// 1. Direct MediaTek / SoC CPU temperature paths (Poco M4 Pro / Helio / Dimensity)
			String[] directPaths = {
				"/proc/mtktz/mtktscpu",
				"/sys/devices/system/cpu/cpu0/cpufreq/cpu_temp",
				"/sys/devices/system/cpu/cpu0/cpufreq/FakeShmoo_cpu_temp",
				"/sys/devices/platform/omap/omap_temp_sensor.0/temperature"
			};
			for (String dp : directPaths) {
				float v = parseTempPath(dp);
				if (v > 5.0f && v < 130.0f) {
					cachedCpuZonePath = dp;
					break;
				}
			}

			// 2. Standard Linux thermal_zone sysfs (Qualcomm, MediaTek, Exynos, Tensor)
			if (cachedCpuZonePath == null) {
				String[] prefixes = { "/sys/class/thermal/thermal_zone", "/sys/devices/virtual/thermal/thermal_zone" };
				String fallback = null;
				for (String pref : prefixes) {
					for (int i = 0; i < 100; i++) {
						String tempPath = pref + i + "/temp";
						float v = parseTempPath(tempPath);
						if (v <= 5.0f || v >= 130.0f) continue;
						if (fallback == null) fallback = tempPath;
						String typ = readLineFile(pref + i + "/type").toLowerCase();
						if (typ.contains("cpu") || typ.contains("cpuss") || typ.contains("mtktscpu")
								|| typ.contains("mtkts") || typ.contains("soc") || typ.contains("ap_ntc")
								|| typ.contains("tsens") || typ.contains("prime") || typ.contains("big")
								|| typ.contains("cluster") || typ.contains("ts_cpu")) {
							cachedCpuZonePath = tempPath;
							break;
						}
					}
					if (cachedCpuZonePath != null) break;
				}
				if (cachedCpuZonePath == null) cachedCpuZonePath = fallback;
			}

			// 3. Fallback: hwmon sensors
			if (cachedCpuZonePath == null) {
				for (int h = 0; h < 16 && cachedCpuZonePath == null; h++) {
					for (int t = 1; t <= 4; t++) {
						String hp = "/sys/class/hwmon/hwmon" + h + "/temp" + t + "_input";
						float v = parseTempPath(hp);
						if (v > 5.0f && v < 130.0f) {
							cachedCpuZonePath = hp;
							break;
						}
					}
				}
			}
		}
		return cachedCpuZonePath != null ? parseTempPath(cachedCpuZonePath) : -1.0f;
	}

	private float parseTempPath(String path) {
		String s = readLineFile(path);
		if (s.isEmpty()) return -1.0f;
		try {
			float v = Float.parseFloat(s);
			if (v >= 1500.0f) v /= 1000.0f;
			else if (v >= 150.0f) v /= 10.0f;
			return v;
		} catch (Throwable ignored) { return -1.0f; }
	}

	private String readLineFile(String path) {
		try (BufferedReader br = new BufferedReader(new FileReader(path))) {
			String l = br.readLine();
			return l != null ? l.trim() : "";
		} catch (Throwable ignored) { return ""; }
	}

	private static final int REQ_PICK_GAME_ZIP = 48291;
	private static final int REQ_PICK_LSFG_DLL = 48292;
	private static final int REQ_PICK_MUSIC_FILES = 48293;

	private void ensureGameDownloadsFoldersAsync() {
		new Thread(() -> {
			try {
				File marker = new File(getFilesDir(), "pitt_dirs_init_v160.txt");
				if (marker.exists()) return;
				String readme = "P.I.T.T NATIVE — Custom Radio Music Folder\n\n"
					+ "Drop your .mp3, .ogg, or .wav music files here (or use the in-game Radio -> Import button)!\n"
					+ "Deposez vos fichiers .mp3, .ogg ou .wav ici (ou utilisez le bouton Importer sur la Radio en jeu) !\n";
				byte[] data = readme.getBytes(StandardCharsets.UTF_8);
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
					try {
						ContentValues cv = new ContentValues();
						cv.put(MediaStore.MediaColumns.DISPLAY_NAME, "README_MUSIC.txt");
						cv.put(MediaStore.MediaColumns.MIME_TYPE, "text/plain");
						cv.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS + "/P.I.T.T NATIVE/Music");
						Uri uri = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, cv);
						if (uri != null) {
							try (OutputStream os = getContentResolver().openOutputStream(uri)) {
								if (os != null) os.write(data);
							}
						}
					} catch (Throwable ignored) {}
				} else {
					File mDir = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "P.I.T.T NATIVE/Music");
					if (!mDir.exists()) mDir.mkdirs();
					try (FileOutputStream fos = new FileOutputStream(new File(mDir, "README_MUSIC.txt"))) {
						fos.write(data);
					}
				}
				try (FileWriter fw = new FileWriter(marker)) {
					fw.write("ok\n");
				}
			} catch (Throwable ignored) {}
		}, "PITT-EnsureDirs").start();
	}

	private void writeMusicStatus(String state, int count) {
		try {
			File out = new File(getFilesDir(), "pitt_music_status.txt");
			try (FileWriter fw = new FileWriter(out)) {
				fw.write("state=" + state + "\ncount=" + count + "\n");
			}
		} catch (Throwable ignored) {}
	}

	private boolean isSupportedAudioName(String name) {
		if (name == null) return false;
		String l = name.toLowerCase(Locale.US);
		return l.endsWith(".mp3") || l.endsWith(".ogg") || l.endsWith(".wav");
	}

	private void syncMusicFromDownloadsAsync() {
		writeMusicStatus("SYNCING", 0);
		new Thread(() -> {
			int copied = 0;
			File dstDir = new File(getFilesDir(), "radio_music");
			if (!dstDir.exists()) dstDir.mkdirs();
			// 1. Direct filesystem scan (works on Android <11 or files owned by app)
			try {
				File dlMusic = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS), "P.I.T.T NATIVE/Music");
				if (dlMusic.exists() && dlMusic.isDirectory()) {
					File[] files = dlMusic.listFiles();
					if (files != null) {
						for (File f : files) {
							if (f.isFile() && isSupportedAudioName(f.getName()) && f.length() > 1024L && f.length() <= 20L * 1024L * 1024L) {
								File target = new File(dstDir, f.getName());
								if (!target.exists() || target.length() != f.length()) {
									try (InputStream is = new java.io.FileInputStream(f);
										 FileOutputStream fos = new FileOutputStream(target)) {
										byte[] buf = new byte[65536];
										int n;
										while ((n = is.read(buf)) > 0) fos.write(buf, 0, n);
										copied++;
									} catch (Throwable ignored) {}
								}
							}
						}
					}
				}
			} catch (Throwable ignored) {}

			// 2. MediaStore.Audio & MediaStore.Downloads scan (Android 10+ Scoped Storage)
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
				Uri[] uris = new Uri[] { MediaStore.Downloads.EXTERNAL_CONTENT_URI, MediaStore.Audio.Media.EXTERNAL_CONTENT_URI };
				for (Uri baseUri : uris) {
					try {
						String[] proj = new String[] { MediaStore.MediaColumns._ID, MediaStore.MediaColumns.DISPLAY_NAME, MediaStore.MediaColumns.RELATIVE_PATH, MediaStore.MediaColumns.SIZE };
						try (android.database.Cursor c = getContentResolver().query(baseUri, proj, null, null, null)) {
							if (c != null) {
								int idCol = c.getColumnIndex(MediaStore.MediaColumns._ID);
								int nmCol = c.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME);
								int rpCol = c.getColumnIndex(MediaStore.MediaColumns.RELATIVE_PATH);
								int szCol = c.getColumnIndex(MediaStore.MediaColumns.SIZE);
								while (c.moveToNext()) {
									String rp = rpCol >= 0 ? c.getString(rpCol) : "";
									String nm = nmCol >= 0 ? c.getString(nmCol) : "";
									long sz = szCol >= 0 ? c.getLong(szCol) : 0L;
									if (rp == null || !rp.contains("P.I.T.T NATIVE/Music")) continue;
									if (!isSupportedAudioName(nm) || sz <= 1024L || sz > 20L * 1024L * 1024L) continue;
									File target = new File(dstDir, nm);
									if (target.exists() && target.length() == sz) continue;
									Uri itemUri = android.content.ContentUris.withAppendedId(baseUri, c.getLong(idCol));
									try (InputStream is = getContentResolver().openInputStream(itemUri);
										 FileOutputStream fos = new FileOutputStream(target)) {
										if (is != null) {
											byte[] buf = new byte[65536];
											int n;
											while ((n = is.read(buf)) > 0) fos.write(buf, 0, n);
											copied++;
										}
									} catch (Throwable ignored) {}
								}
							}
						}
					} catch (Throwable ignored) {}
				}
			}

			int total = 0;
			File[] all = dstDir.listFiles();
			if (all != null) {
				for (File f : all) {
					if (f.isFile() && isSupportedAudioName(f.getName())) total++;
				}
			}
			Log.i("PITT_MUSIC", "Synced music folder: copied=" + copied + ", total=" + total);
			writeMusicStatus("DONE", total);
		}, "PITT-MusicSync").start();
	}

	private String queryDisplayName(Uri uri) {
		try (android.database.Cursor c = getContentResolver().query(uri, new String[] { android.provider.OpenableColumns.DISPLAY_NAME }, null, null, null)) {
			if (c != null && c.moveToFirst()) {
				String s = c.getString(0);
				if (s != null && !s.isEmpty()) return s;
			}
		} catch (Throwable ignored) {}
		return "track_" + System.currentTimeMillis() + ".mp3";
	}

	private void importPickedMusicAsync(final List<Uri> uris) {
		writeMusicStatus("IMPORTING", 0);
		new Thread(() -> {
			File dstDir = new File(getFilesDir(), "radio_music");
			if (!dstDir.exists()) dstDir.mkdirs();
			int imported = 0;
			for (Uri u : uris) {
				try {
					String nm = queryDisplayName(u).replace('/', '_').replace('\\', '_');
					if (!isSupportedAudioName(nm)) continue;
					File target = new File(dstDir, nm);
					long totalBytes = 0L;
					try (InputStream is = getContentResolver().openInputStream(u);
						 FileOutputStream fos = new FileOutputStream(target)) {
						if (is == null) continue;
						byte[] buf = new byte[65536];
						int n;
						while ((n = is.read(buf)) > 0) {
							totalBytes += n;
							if (totalBytes > 20L * 1024L * 1024L) break;
							fos.write(buf, 0, n);
						}
					}
					if (totalBytes > 1024L && totalBytes <= 20L * 1024L * 1024L) {
						imported++;
					} else {
						target.delete();
					}
				} catch (Throwable ignored) {}
			}
			int total = 0;
			File[] all = dstDir.listFiles();
			if (all != null) {
				for (File f : all) {
					if (f.isFile() && isSupportedAudioName(f.getName())) total++;
				}
			}
			Log.i("PITT_MUSIC", "Imported picked audio files: imported=" + imported + ", total=" + total);
			writeMusicStatus("DONE", total);
		}, "PITT-MusicImport").start();
	}
	private Uri lastPickedZipUri = null;
	private volatile boolean zipExtractBusy = false;
	private final Handler zipCmdHandler = new Handler(Looper.getMainLooper());
	private final Runnable zipCmdPoll = new Runnable() {
		@Override
		public void run() {
			if (!telemetryRunning) {
				return;
			}
			checkZipCommandFile();
			zipCmdHandler.postDelayed(this, 250);
		}
	};

	private void writeZipStatus(String state, int progress, String detail) {
		try {
			File out = new File(getFilesDir(), "pitt_zip_status.txt");
			StringBuilder sb = new StringBuilder();
			sb.append("state=").append(state).append('\n');
			sb.append("progress=").append(progress).append('\n');
			sb.append("detail=").append(detail == null ? "" : detail).append('\n');
			try (FileWriter fw = new FileWriter(out)) {
				fw.write(sb.toString());
			}
		} catch (Throwable ignored) {}
	}

	private void checkZipCommandFile() {
		File cmdFile = new File(getFilesDir(), "pitt_zip_cmd.txt");
		if (!cmdFile.exists()) {
			return;
		}
		String cmd = readLineFile(cmdFile.getAbsolutePath());
		cmdFile.delete();
		if ("PICK_ZIP".equals(cmd)) {
			if (zipExtractBusy) {
				return;
			}
			try {
				writeZipStatus("PICKING", 0, "");
				Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				// Use "*/*" WITHOUT EXTRA_MIME_TYPES so Android SAF never greys out .rar files
				// (format & projectpitt.pck integrity are validated strictly via magic bytes right after selection)
				intent.setType("*/*");
				intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION | Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION);
				startActivityForResult(intent, REQ_PICK_GAME_ZIP);
			} catch (Throwable t) {
				Log.e("PITT_ZIP", "SAF picker error: " + t.getMessage());
				writeZipStatus("ERROR", 0, "PICKER_FAILED");
			}
		} else if ("PICK_DLL".equals(cmd)) {
			try {
				writeDllStatus("PICKING", "");
				Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				intent.setType("*/*");
				intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
				startActivityForResult(intent, REQ_PICK_LSFG_DLL);
			} catch (Throwable t) {
				Log.e("PITT_LSFG", "DLL picker error: " + t.getMessage());
				writeDllStatus("ERROR", "PICKER_FAILED");
			}
		} else if ("QUIT_APP".equals(cmd)) {
			try {
				finishAffinity();
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
					finishAndRemoveTask();
				}
			} catch (Throwable ignored) {}
			Runtime.getRuntime().exit(0);
		} else if ("RESTART_APP".equals(cmd)) {
			try {
				Intent launchIntent = getPackageManager().getLaunchIntentForPackage(getPackageName());
				if (launchIntent != null && launchIntent.getComponent() != null) {
					Intent mainIntent = Intent.makeRestartActivityTask(launchIntent.getComponent());
					startActivity(mainIntent);
					Runtime.getRuntime().exit(0);
				}
			} catch (Throwable t) {
				Log.e("PITT_LSFG", "Auto-restart failed: " + t.getMessage());
			}
		} else if (cmd != null && cmd.startsWith("OTA_UPDATE|")) {
			String apkUrl = cmd.substring("OTA_UPDATE|".length()).trim();
			if (!apkUrl.isEmpty() && !otaBusy) {
				downloadAndInstallOtaAsync(apkUrl);
			}
		} else if ("SYNC_MUSIC".equals(cmd)) {
			syncMusicFromDownloadsAsync();
		} else if ("PICK_MUSIC".equals(cmd)) {
			try {
				writeMusicStatus("PICKING", 0);
				Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				intent.setType("audio/*");
				intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
				intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
				startActivityForResult(intent, REQ_PICK_MUSIC_FILES);
			} catch (Throwable t) {
				Log.e("PITT_MUSIC", "Music picker error: " + t.getMessage());
				writeMusicStatus("ERROR", 0);
			}
		} else if ("DELETE_ZIP".equals(cmd)) {
			boolean deleted = false;
			if (lastPickedZipUri != null) {
				try {
					deleted = DocumentsContract.deleteDocument(getContentResolver(), lastPickedZipUri);
				} catch (Throwable t) {
					Log.w("PITT_ZIP", "SAF delete refused (non-fatal): " + t.getMessage());
				}
				lastPickedZipUri = null;
			}
			writeZipStatus(deleted ? "DELETED" : "DELETE_SKIPPED", 100, "");
		}
	}

	private volatile boolean otaBusy = false;
	private volatile File pendingOtaApk = null;

	private void writeOtaStatus(String state, int pct, int mbDone, int mbTotal, String detail) {
		try {
			File out = new File(getFilesDir(), "pitt_ota_status.txt");
			try (FileWriter fw = new FileWriter(out)) {
				fw.write("state=" + state + "\npct=" + pct + "\nmb_done=" + mbDone + "\nmb_total=" + mbTotal + "\ndetail=" + (detail == null ? "" : detail) + "\n");
			}
		} catch (Throwable ignored) {}
	}

	private void downloadAndInstallOtaAsync(final String initialUrl) {
		otaBusy = true;
		writeOtaStatus("DOWNLOADING", 0, 0, 0, "");
		new Thread(() -> {
			HttpURLConnection conn = null;
			try {
				String currentUrl = initialUrl;
				for (int redir = 0; redir < 6; redir++) {
					conn = (HttpURLConnection) new URL(currentUrl).openConnection();
					conn.setInstanceFollowRedirects(false);
					conn.setConnectTimeout(15000);
					conn.setReadTimeout(30000);
					conn.setRequestProperty("User-Agent", "PITT-NATIVE-OTA");
					int code = conn.getResponseCode();
					if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
						String loc = conn.getHeaderField("Location");
						conn.disconnect();
						if (loc == null || loc.isEmpty()) throw new Exception("Empty redirect");
						currentUrl = loc;
					} else if (code == 200) {
						break;
					} else {
						throw new Exception("HTTP " + code);
					}
				}
				if (conn == null) throw new Exception("No connection");
				long totalBytes = conn.getContentLengthLong();
				int mbTotal = totalBytes > 0 ? (int) Math.max(1, Math.round(totalBytes / (1024.0 * 1024.0))) : 0;

				File otaDir = new File(getCacheDir(), "ota");
				if (!otaDir.exists()) otaDir.mkdirs();
				File tmpFile = new File(otaDir, "pitt_update.apk.tmp");
				File apkFile = new File(otaDir, "pitt_update.apk");
				if (tmpFile.exists()) tmpFile.delete();

				long done = 0;
				int lastPct = -1;
				try (BufferedInputStream in = new BufferedInputStream(conn.getInputStream(), 65536);
					 BufferedOutputStream out = new BufferedOutputStream(new java.io.FileOutputStream(tmpFile), 65536)) {
					byte[] buf = new byte[65536];
					int read;
					while ((read = in.read(buf)) != -1) {
						out.write(buf, 0, read);
						done += read;
						int pct = totalBytes > 0 ? (int) Math.min(99, (done * 100L) / totalBytes) : 0;
						if (pct != lastPct) {
							lastPct = pct;
							int mbDone = (int) Math.round(done / (1024.0 * 1024.0));
							writeOtaStatus("DOWNLOADING", pct, mbDone, mbTotal, "");
						}
					}
					out.flush();
				}
				conn.disconnect();

				// Verify valid APK (ZIP magic bytes PK\x03\x04 and > 10 MB)
				if (tmpFile.length() < 10L * 1024L * 1024L) {
					tmpFile.delete();
					throw new Exception("APK too small");
				}
				byte[] hdr = new byte[4];
				try (java.io.FileInputStream fis = new java.io.FileInputStream(tmpFile)) {
					if (fis.read(hdr) < 4 || hdr[0] != 0x50 || hdr[1] != 0x4B || hdr[2] != 0x03 || hdr[3] != 0x04) {
						tmpFile.delete();
						throw new Exception("Invalid APK header");
					}
				}
				if (apkFile.exists()) apkFile.delete();
				if (!tmpFile.renameTo(apkFile)) {
					throw new Exception("Rename failed");
				}

				writeOtaStatus("INSTALLING", 100, mbTotal, mbTotal, "");
				runOnUiThread(() -> launchApkInstaller(apkFile));
			} catch (Throwable t) {
				Log.e("PITT_OTA", "OTA update failed: " + t.getMessage());
				writeOtaStatus("ERROR", 0, 0, 0, t.getMessage() != null ? t.getMessage() : "FAILED");
			} finally {
				if (conn != null) {
					try { conn.disconnect(); } catch (Throwable ignored) {}
				}
				otaBusy = false;
			}
		}, "PITT-OTA-Download").start();
	}

	private void launchApkInstaller(File apkFile) {
		try {
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !getPackageManager().canRequestPackageInstalls()) {
				pendingOtaApk = apkFile;
				writeOtaStatus("NEED_PERM", 100, 0, 0, "");
				Intent permIntent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:" + getPackageName()));
				permIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
				startActivity(permIntent);
				return;
			}
			pendingOtaApk = null;
			Uri apkUri = FileProvider.getUriForFile(this, getPackageName() + ".ota_provider", apkFile);
			Intent installIntent = new Intent(Intent.ACTION_VIEW);
			installIntent.setDataAndType(apkUri, "application/vnd.android.package-archive");
			installIntent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
			startActivity(installIntent);
		} catch (Throwable t) {
			Log.e("PITT_OTA", "Installer launch failed: " + t.getMessage());
			writeOtaStatus("ERROR", 0, 0, 0, t.getMessage() != null ? t.getMessage() : "INSTALL_FAILED");
		}
	}

	private void writeDllStatus(String state, String detail) {
		try {
			File out = new File(getFilesDir(), "pitt_dll_status.txt");
			try (FileWriter fw = new FileWriter(out)) {
				fw.write("state=" + state + "\ndetail=" + (detail == null ? "" : detail) + "\n");
			}
		} catch (Throwable ignored) {}
	}

	private void importLsfgDllAsync(final Uri dllUri) {
		writeDllStatus("IMPORTING", "");
		new Thread(() -> {
			File lsfgDir = new File(getFilesDir(), "lsfg");
			if (!lsfgDir.exists()) lsfgDir.mkdirs();
			File tmpDll = new File(lsfgDir, "Lossless.dll.tmp");
			File finalDll = new File(lsfgDir, "Lossless.dll");
			if (tmpDll.exists()) tmpDll.delete();
			try (InputStream is = getContentResolver().openInputStream(dllUri)) {
				if (is == null) {
					writeDllStatus("ERROR", "CANNOT_OPEN");
					return;
				}
				byte[] buf = new byte[65536];
				long total = 0;
				boolean checkedMz = false;
				int dxbcCount = 0;
				try (BufferedOutputStream bos = new BufferedOutputStream(new FileOutputStream(tmpDll), 65536)) {
					int n;
					while ((n = is.read(buf)) > 0) {
						if (!checkedMz) {
							if (n < 2 || buf[0] != 'M' || buf[1] != 'Z') {
								writeDllStatus("ERROR", "INVALID_DLL");
								tmpDll.delete();
								return;
							}
							checkedMz = true;
						}
						for (int i = 0; i <= n - 4; i++) {
							if (buf[i] == 'D' && buf[i + 1] == 'X' && buf[i + 2] == 'B' && buf[i + 3] == 'C') {
								dxbcCount++;
							}
						}
						bos.write(buf, 0, n);
						total += n;
					}
				}
				if (total < 500000L || dxbcCount < 10) {
					tmpDll.delete();
					writeDllStatus("ERROR", "INVALID_DLL");
					return;
				}
				if (finalDll.exists()) finalDll.delete();
				if (!tmpDll.renameTo(finalDll)) {
					tmpDll.delete();
					writeDllStatus("ERROR", "SAVE_FAILED");
					return;
				}
				Log.i("PITT_LSFG", "Imported user Lossless.dll (" + total + " bytes, dxbc=" + dxbcCount + ")");
				writeDllStatus("DONE", "OK");
			} catch (Throwable t) {
				if (tmpDll.exists()) tmpDll.delete();
				writeDllStatus("ERROR", "IMPORT_ERROR");
			}
		}, "PITT-DllImport").start();
	}

	@Override
	protected void onActivityResult(int requestCode, int resultCode, Intent data) {
		if (requestCode == REQ_PICK_MUSIC_FILES) {
			if (resultCode != Activity.RESULT_OK || data == null) {
				writeMusicStatus("CANCELLED", 0);
				return;
			}
			List<Uri> picked = new ArrayList<>();
			if (data.getClipData() != null) {
				int cnt = data.getClipData().getItemCount();
				for (int i = 0; i < cnt; i++) {
					Uri u = data.getClipData().getItemAt(i).getUri();
					if (u != null) picked.add(u);
				}
			} else if (data.getData() != null) {
				picked.add(data.getData());
			}
			if (picked.isEmpty()) {
				writeMusicStatus("CANCELLED", 0);
			} else {
				importPickedMusicAsync(picked);
			}
			return;
		}
		if (requestCode == REQ_PICK_LSFG_DLL) {
			if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
				writeDllStatus("CANCELLED", "");
				return;
			}
			importLsfgDllAsync(data.getData());
			return;
		}
		if (requestCode == REQ_PICK_GAME_ZIP) {
			if (resultCode != Activity.RESULT_OK || data == null || data.getData() == null) {
				writeZipStatus("CANCELLED", 0, "");
				return;
			}
			final Uri uri = data.getData();
			lastPickedZipUri = uri;
			try {
				getContentResolver().takePersistableUriPermission(
					uri,
					Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_GRANT_WRITE_URI_PERMISSION
				);
			} catch (Throwable ignored) {}
			extractSteamZipAsync(uri);
			return;
		}
		super.onActivityResult(requestCode, resultCode, data);
	}

	private void extractSteamZipAsync(final Uri archiveUri) {
		zipExtractBusy = true;
		writeZipStatus("EXTRACTING", 1, "SCANNING");
		new Thread(() -> {
			File gameDir = new File(getFilesDir(), "game_data");
			if (!gameDir.exists()) {
				gameDir.mkdirs();
			}
			File tmpPck = new File(gameDir, "projectpitt.pck.tmp");
			File finalPck = new File(gameDir, "projectpitt.pck");
			if (tmpPck.exists()) {
				tmpPck.delete();
			}
			try {
				// 1. Detect archive format by magic bytes (ZIP = PK\x03\x04, RAR4/RAR5 = Rar!\x1A\x07)
				byte[] header = new byte[8];
				int hRead = 0;
				try (InputStream probe = getContentResolver().openInputStream(archiveUri)) {
					if (probe == null) {
						writeZipStatus("ERROR", 0, "CANNOT_OPEN");
						zipExtractBusy = false;
						return;
					}
					hRead = probe.read(header);
				}
				boolean isZip = (hRead >= 4 && header[0] == 'P' && header[1] == 'K' && header[2] == 0x03 && header[3] == 0x04);
				boolean isRar = (hRead >= 6 && header[0] == 'R' && header[1] == 'a' && header[2] == 'r' && header[3] == '!' && header[4] == 0x1A && header[5] == 0x07);

				boolean extractedOk = false;
				if (isZip) {
					extractedOk = extractFromZipStream(archiveUri, tmpPck);
				} else if (isRar) {
					extractedOk = extractFromRarArchive(archiveUri, tmpPck);
				} else {
					writeZipStatus("ERROR", 0, "INVALID_ZIP");
					zipExtractBusy = false;
					return;
				}

				if (!extractedOk) {
					if (tmpPck.exists()) tmpPck.delete();
					zipExtractBusy = false;
					return;
				}
				if (finalPck.exists()) {
					finalPck.delete();
				}
				if (!tmpPck.renameTo(finalPck)) {
					writeZipStatus("ERROR", 0, "SAVE_FAILED");
					zipExtractBusy = false;
					return;
				}
				writeZipStatus("DONE", 100, "OK");
			} catch (Throwable t) {
				Log.e("PITT_ZIP", "Extract failed: " + t.getMessage());
				if (tmpPck.exists()) tmpPck.delete();
				writeZipStatus("ERROR", 0, "EXTRACT_ERROR");
			} finally {
				zipExtractBusy = false;
			}
		}, "PITT-ArchiveExtract").start();
	}

	private boolean extractFromZipStream(Uri zipUri, File tmpPck) throws Exception {
		try (InputStream rawIs = getContentResolver().openInputStream(zipUri)) {
			if (rawIs == null) {
				writeZipStatus("ERROR", 0, "CANNOT_OPEN");
				return false;
			}
			ZipInputStream zis = new ZipInputStream(new BufferedInputStream(rawIs, 262144));
			ZipEntry entry;
			while ((entry = zis.getNextEntry()) != null) {
				if (entry.isDirectory()) continue;
				String nameLower = entry.getName().replace('\\', '/').toLowerCase();
				String baseName = nameLower.contains("/") ? nameLower.substring(nameLower.lastIndexOf('/') + 1) : nameLower;
				if (baseName.equals("projectpitt.pck") || baseName.equals("project p.i.t.t.pck") || baseName.endsWith(".pck")) {
					long expectedBytes = entry.getSize() > 0 ? entry.getSize() : 195000000L;
					byte[] buf = new byte[262144];
					long totalRead = 0;
					boolean magicChecked = false;
					int lastPct = 1;
					try (BufferedOutputStream bos = new BufferedOutputStream(new FileOutputStream(tmpPck), 262144)) {
						int n;
						while ((n = zis.read(buf)) > 0) {
							if (!magicChecked) {
								if (n < 4 || buf[0] != 'G' || buf[1] != 'D' || buf[2] != 'P' || buf[3] != 'C') {
									writeZipStatus("ERROR", 0, "INVALID_PCK_MAGIC");
									return false;
								}
								magicChecked = true;
							}
							bos.write(buf, 0, n);
							totalRead += n;
							int pct = (int) Math.min(98L, Math.max(2L, (totalRead * 98L) / expectedBytes));
							if (pct != lastPct) {
								lastPct = pct;
								writeZipStatus("EXTRACTING", pct, "");
							}
						}
					}
					if (totalRead < 50L * 1024L * 1024L) {
						writeZipStatus("ERROR", 0, "INVALID_ZIP");
						return false;
					}
					return true;
				}
			}
		}
		writeZipStatus("ERROR", 0, "INVALID_ZIP");
		return false;
	}

	private boolean extractFromRarArchive(Uri rarUri, File tmpPck) throws Exception {
		File tmpRar = new File(getCacheDir(), "pitt_import_tmp.rar");
		if (tmpRar.exists()) tmpRar.delete();
		try {
			// Step 1: Copy SAF stream to seekable temp file (progress 1% -> 35%)
			long estRarSize = 180000000L;
			try (InputStream is = getContentResolver().openInputStream(rarUri);
			     BufferedOutputStream fos = new BufferedOutputStream(new FileOutputStream(tmpRar), 262144)) {
				if (is == null) {
					writeZipStatus("ERROR", 0, "CANNOT_OPEN");
					return false;
				}
				byte[] buf = new byte[262144];
				long copied = 0;
				int lastPct = 1;
				int n;
				while ((n = is.read(buf)) > 0) {
					fos.write(buf, 0, n);
					copied += n;
					int pct = (int) Math.min(35L, Math.max(2L, (copied * 35L) / estRarSize));
					if (pct != lastPct) {
						lastPct = pct;
						writeZipStatus("EXTRACTING", pct, "");
					}
				}
			}

			// Step 2: Open RAR4/RAR5 archive via native ARM64 7-Zip-JBinding and extract projectpitt.pck (35% -> 98%)
			try (RandomAccessFile raf = new RandomAccessFile(tmpRar, "r");
			     IInArchive inArchive = SevenZip.openInArchive(null, new RandomAccessFileInStream(raf))) {
				ISimpleInArchive simple = inArchive.getSimpleInterface();
				ISimpleInArchiveItem targetItem = null;
				for (ISimpleInArchiveItem item : simple.getArchiveItems()) {
					if (item.isFolder()) continue;
					String p = item.getPath();
					if (p == null) continue;
					String nameLower = p.replace('\\', '/').toLowerCase();
					String baseName = nameLower.contains("/") ? nameLower.substring(nameLower.lastIndexOf('/') + 1) : nameLower;
					if (baseName.equals("projectpitt.pck") || baseName.equals("project p.i.t.t.pck") || baseName.endsWith(".pck")) {
						targetItem = item;
						break;
					}
				}
				if (targetItem == null) {
					writeZipStatus("ERROR", 0, "INVALID_ZIP");
					return false;
				}

				final long expectedBytes = (targetItem.getSize() != null && targetItem.getSize() > 0) ? targetItem.getSize() : 195000000L;
				final long[] totalWritten = { 0L };
				final boolean[] magicOk = { false };
				final boolean[] magicBad = { false };
				final int[] lastPct = { 35 };

				try (BufferedOutputStream bos = new BufferedOutputStream(new FileOutputStream(tmpPck), 262144)) {
					targetItem.extractSlow(data -> {
						try {
							if (!magicOk[0] && !magicBad[0]) {
								if (data.length < 4 || data[0] != 'G' || data[1] != 'D' || data[2] != 'P' || data[3] != 'C') {
									magicBad[0] = true;
									return 0;
								}
								magicOk[0] = true;
							}
							if (magicBad[0]) return 0;
							bos.write(data);
							totalWritten[0] += data.length;
							int pct = 35 + (int) Math.min(63L, (totalWritten[0] * 63L) / expectedBytes);
							if (pct != lastPct[0]) {
								lastPct[0] = pct;
								writeZipStatus("EXTRACTING", pct, "");
							}
							return data.length;
						} catch (Throwable e) {
							return 0;
						}
					});
				}
				if (magicBad[0] || totalWritten[0] < 50L * 1024L * 1024L) {
					writeZipStatus("ERROR", 0, "INVALID_PCK_MAGIC");
					return false;
				}
				return true;
			}
		} finally {
			if (tmpRar.exists()) tmpRar.delete();
		}
	}

	@Override
	public void onResume() {
		super.onResume();
		activityResumed = true;
		resumeTimestampMs = System.currentTimeMillis();
		freezeDumpedThisHang = false;
		requestHighestRefreshRate();
		updateWindowAppearance.run();
		if (!telemetryRunning) {
			telemetryRunning = true;
			telemetryHandler.post(telemetryTick);
			zipCmdHandler.post(zipCmdPoll);
		}
		if (pendingOtaApk != null && pendingOtaApk.exists()) {
			if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || getPackageManager().canRequestPackageInstalls()) {
				File f = pendingOtaApk;
				pendingOtaApk = null;
				launchApkInstaller(f);
			}
		}
	}

	@Override
	public void onPause() {
		activityResumed = false;
		telemetryRunning = false;
		telemetryHandler.removeCallbacks(telemetryTick);
		zipCmdHandler.removeCallbacks(zipCmdPoll);
		super.onPause();
	}

	@Override
	public void onWindowFocusChanged(boolean hasFocus) {
		super.onWindowFocusChanged(hasFocus);
		if (hasFocus) {
			updateWindowAppearance.run();
		}
	}

	@Override
	public void onGodotMainLoopStarted() {
		super.onGodotMainLoopStarted();
		runOnUiThread(updateWindowAppearance);
	}

	@Override
	public void onGodotForceQuit(Godot instance) {
		if (!BuildConfig.FLAVOR.equals("instrumented")) {
			// For instrumented builds, we disable force-quitting to allow the instrumented tests to complete
			// successfully, otherwise they fail when the process crashes.
			super.onGodotForceQuit(instance);
		}
	}

	@Override
	protected boolean isPiPEnabled() {
		return true;
	}
}
