package com.iqoo.reversetether;

import android.content.ComponentName;
import android.content.Intent;
import android.service.quicksettings.Tile;
import android.service.quicksettings.TileService;

import java.net.NetworkInterface;
import java.util.Collections;
import java.util.Enumeration;

public class ReverseTetherTileService extends TileService {

    private static final String GNIREHTET_PKG = "com.genymobile.gnirehtet";
    private static final String GNIREHTET_ACT = "com.genymobile.gnirehtet.GnirehtetActivity";

    @Override
    public void onStartListening() {
        super.onStartListening();
        updateTileState();
    }

    @Override
    public void onClick() {
        super.onClick();
        boolean isActive = isVpnActive();

        Intent intent = new Intent(isActive ? "com.genymobile.gnirehtet.STOP" : "com.genymobile.gnirehtet.START");
        intent.setComponent(new ComponentName(GNIREHTET_PKG, GNIREHTET_ACT));
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        startActivityAndCollapse(intent);

        // Update tile
        Tile tile = getQsTile();
        if (tile != null) {
            tile.setState(isActive ? Tile.STATE_INACTIVE : Tile.STATE_ACTIVE);
            tile.setSubtitle(isActive ? "Off" : "Connecting...");
            tile.updateTile();
        }
    }

    private void updateTileState() {
        Tile tile = getQsTile();
        if (tile != null) {
            boolean active = isVpnActive();
            tile.setState(active ? Tile.STATE_ACTIVE : Tile.STATE_INACTIVE);
            tile.setSubtitle(active ? "Connected" : "Off");
            tile.updateTile();
        }
    }

    private boolean isVpnActive() {
        try {
            Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
            if (interfaces != null) {
                for (NetworkInterface intf : Collections.list(interfaces)) {
                    if (intf.isUp() && (intf.getName().startsWith("tun") || intf.getName().startsWith("vpn"))) {
                        return true;
                    }
                }
            }
        } catch (Exception ignored) {}
        return false;
    }
}
