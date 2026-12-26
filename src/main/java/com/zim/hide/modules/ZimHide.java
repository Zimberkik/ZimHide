package com.zim.hide.modules;

import meteordevelopment.meteorclient.settings.BoolSetting;
import meteordevelopment.meteorclient.settings.Setting;
import meteordevelopment.meteorclient.settings.SettingGroup;
import meteordevelopment.meteorclient.systems.modules.Categories;
import meteordevelopment.meteorclient.systems.modules.Module;
import meteordevelopment.meteorclient.systems.modules.Modules;

/**
 * ZimHide — модуль в стандартной вкладке Render.
 *
 * Две независимые галочки:
 *   1) скрыть-чат     — чат не рисуется на экране во время игры, но при нажатии T или /
 *                       открывается обычный экран чата, и там всё видно (история, ввод).
 *   2) скрыть-сайдбар — не рисуется сайдбар (таблица счёта справа).
 *
 * Ничего не отключает: сообщения по-прежнему приходят и копятся в истории чата,
 * просто HUD их не рисует.
 */
public class ZimHide extends Module {
    private final SettingGroup sgGeneral = settings.getDefaultGroup();

    private final Setting<Boolean> hideChatSetting = sgGeneral.add(new BoolSetting.Builder()
        .name("скрыть-чат")
        .description("Не рисует чат на экране во время игры. По T или / чат открывается как обычно.")
        .defaultValue(true)
        .build()
    );

    private final Setting<Boolean> hideSidebarSetting = sgGeneral.add(new BoolSetting.Builder()
        .name("скрыть-сайдбар")
        .description("Не рисует сайдбар (таблицу счёта) справа на экране.")
        .defaultValue(true)
        .build()
    );

    public ZimHide() {
        super(Categories.Render, "zim-hide", "Скрывает чат и сайдбар на экране. Чат при этом работает — просто не рисуется.");
    }

    /** Нужно ли сейчас прятать чат. */
    public boolean hideChat() {
        return isActive() && hideChatSetting.get();
    }

    /** Нужно ли сейчас прятать сайдбар. */
    public boolean hideSidebar() {
        return isActive() && hideSidebarSetting.get();
    }

    /** Хелпер для миксинов: модуль или null, если он почему-то не зарегистрирован. */
    public static ZimHide instance() {
        return Modules.get().get(ZimHide.class);
    }
}
