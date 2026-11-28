package com.arenamod.trapmenu;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.fabricmc.fabric.api.client.rendering.v1.WorldRenderContext;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.option.KeyBinding;
import net.minecraft.client.util.InputUtil;
import net.minecraft.util.Identifier;
import org.lwjgl.glfw.GLFW;

public class TrapMenuMod implements ClientModInitializer {
    public static final String MOD_ID = "trapmenu";
    public static final KeyBinding OPEN_MENU = KeyBindingHelper.registerKeyBinding(new KeyBinding(
            "key." + MOD_ID + ".openMenu",
            InputUtil.Type.KEYSYM,
            GLFW.GLFW_KEY_R,
            "category." + MOD_ID
    ));

    @Override
    public void onInitializeClient() {
        // Зарегистрировать обработчик нажатия клавиши R
        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            if (client.player != null && OPEN_MENU.isPressed()) {
                // Открыть меню с ловушками
                MinecraftClient.getInstance().execute(() -> {
                    MinecraftClient.getInstance().player.sendMessage(
                            net.minecraft.text.Text.literal("Меню ловушек открыто! Схемы будут отображаться..."),
                            false
                    );
                    // Здесь будет логика отображения меню и схем
                    // Например: TrapMenuScreen.open();
                });
            }
        });

        // Регистрация рендеринга схем (в реальном коде будет сложнее)
        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            // Логика отображения схемы при выборе ловушки в меню
        });
    }
}
