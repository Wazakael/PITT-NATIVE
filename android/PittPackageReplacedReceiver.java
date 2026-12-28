package com.godot.game;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

/**
 * Relance automatiquement P.I.T.T NATIVE dès qu'une mise à jour APK de secours se termine
 * (ACTION_MY_PACKAGE_REPLACED), évitant de renvoyer l'utilisateur sur le bureau Android.
 */
public class PittPackageReplacedReceiver extends BroadcastReceiver {
    private static final String TAG = "PittOtaRelaunch";

    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent == null || !Intent.ACTION_MY_PACKAGE_REPLACED.equals(intent.getAction())) {
            return;
        }
        try {
            Intent launch = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
            if (launch != null) {
                launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
                context.startActivity(launch);
                Log.i(TAG, "Auto-relaunched P.I.T.T NATIVE after APK update.");
            }
        } catch (Throwable t) {
            Log.e(TAG, "Failed to auto-relaunch after package replacement", t);
        }
    }
}
