package com.zim.hide.mixin;

import com.zim.hide.modules.ZimHide;
import net.minecraft.client.DeltaTracker;
import net.minecraft.client.gui.GuiGraphicsExtractor;
import net.minecraft.client.gui.Hud;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

/**
 * Режем отрисовку HUD-чата и сайдбара ещё до того, как они попадут в GuiRenderState.
 *
 * extractChat              — рисует чат в HUD (не в экране чата!).
 * extractScoreboardSidebar — рисует сайдбар (таблицу счёта).
 *
 * Экран чата (T, /) рисует историю сам через ChatScreen.extractRenderState, поэтому
 * при открытом чате всё остаётся на месте.
 */
@Mixin(Hud.class)
public class HudMixin {
    @Inject(method = "extractChat", at = @At("HEAD"), cancellable = true)
    private void zim$hideChat(GuiGraphicsExtractor graphics, DeltaTracker deltaTracker, CallbackInfo ci) {
        ZimHide module = ZimHide.instance();
        if (module != null && module.hideChat()) ci.cancel();
    }

    @Inject(method = "extractScoreboardSidebar", at = @At("HEAD"), cancellable = true)
    private void zim$hideSidebar(GuiGraphicsExtractor graphics, DeltaTracker deltaTracker, CallbackInfo ci) {
        ZimHide module = ZimHide.instance();
        if (module != null && module.hideSidebar()) ci.cancel();
    }
}
