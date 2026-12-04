package com.iqoo.reversetether;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.graphics.Color;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;

import java.net.NetworkInterface;
import java.util.Collections;
import java.util.Enumeration;

public class MainActivity extends Activity implements View.OnClickListener, Runnable {

    private TextView txtStatus;
    private TextView txtDetails;
    private Button btnStart;
    private Button btnStop;
    private Handler handler;

    private static final String GNIREHTET_PKG = "com.genymobile.gnirehtet";
    private static final String GNIREHTET_ACT = "com.genymobile.gnirehtet.GnirehtetActivity";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        txtStatus = (TextView) findViewById(R.id.txt_status);
        txtDetails = (TextView) findViewById(R.id.txt_details);
        btnStart = (Button) findViewById(R.id.btn_start);
        btnStop = (Button) findViewById(R.id.btn_stop);

        btnStart.setOnClickListener(this);
        btnStop.setOnClickListener(this);

        handler = new Handler(Looper.getMainLooper());
    }

    @Override
    public void onClick(View v) {
        int id = v.getId();
        if (id == R.id.btn_start) {
            startReverseTether();
        } else if (id == R.id.btn_stop) {
            stopReverseTether();
        }
    }

    @Override
    public void run() {
        updateStatus();
        if (handler != null) {
            handler.postDelayed(this, 1500);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        updateStatus();
        if (handler != null) {
            handler.post(this);
        }
    }

    @Override
    protected void onPause() {
        super.onPause();
        if (handler != null) {
            handler.removeCallbacks(this);
        }
    }

    private void startReverseTether() {
        try {
            Intent intent = new Intent("com.genymobile.gnirehtet.START");
            intent.setComponent(new ComponentName(GNIREHTET_PKG, GNIREHTET_ACT));
            startActivity(intent);
            Toast.makeText(this, "Starting Reverse Tethering...", Toast.LENGTH_SHORT).show();
        } catch (Exception e) {
            Toast.makeText(this, "Error: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
    }

    private void stopReverseTether() {
        try {
            Intent intent = new Intent("com.genymobile.gnirehtet.STOP");
            intent.setComponent(new ComponentName(GNIREHTET_PKG, GNIREHTET_ACT));
            startActivity(intent);
            Toast.makeText(this, "Stopped Reverse Tethering", Toast.LENGTH_SHORT).show();
        } catch (Exception e) {
            Toast.makeText(this, "Error: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
    }

    private void updateStatus() {
        boolean isVpnActive = false;
        String vpnInterface = "None";

        try {
            Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
            if (interfaces != null) {
                for (NetworkInterface intf : Collections.list(interfaces)) {
                    if (intf.isUp() && (intf.getName().startsWith("tun") || intf.getName().startsWith("vpn"))) {
                        isVpnActive = true;
                        vpnInterface = intf.getName();
                        break;
                    }
                }
            }
        } catch (Exception ignored) {}

        if (isVpnActive) {
            txtStatus.setText("CONNECTED (ACTIVE)");
            txtStatus.setTextColor(Color.parseColor("#00E676"));
            txtDetails.setText("Tunnel: " + vpnInterface + " | USB Internet Online");
        } else {
            txtStatus.setText("DISCONNECTED");
            txtStatus.setTextColor(Color.parseColor("#E53935"));
            txtDetails.setText("Plug USB into PC and tap Start");
        }
    }
}
