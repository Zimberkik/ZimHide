package com.zim.hide;

import com.zim.hide.modules.ZimHide;
import meteordevelopment.meteorclient.addons.MeteorAddon;
import meteordevelopment.meteorclient.systems.modules.Modules;

/**
 * Meteor-аддон ZimHide.
 * Один модуль в стандартной вкладке Render: скрыть чат и/или сайдбар (счёт).
 */
public class ZimHideAddon extends MeteorAddon {
    @Override
    public void onInitialize() {
        Modules.get().add(new ZimHide());
    }

    @Override
    public String getPackage() {
        return "com.zim.hide";
    }
}
