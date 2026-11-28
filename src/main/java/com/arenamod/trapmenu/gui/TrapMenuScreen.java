package com.arenamod.trapmenu.gui;

import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.text.Text;
import net.minecraft.client.MinecraftClient;

public class TrapMenuScreen extends Screen {
    public TrapMenuScreen() {
        super(Text.literal("Меню ловушек"));
    }

    @Override
    protected void init() {
        super.init();
        int y = 30;
        
        // Список ловушек из интернета
        String[] traps = {
            "Front Door Drop",
            "Loot Chest Trap",
            "Crafting Table Trap",
            "Sweet Dreams Bed Trap",
            "Fake Diamond Mine",
            "Powder Snow Pit",
            "One-Shot Arrow Railgun",
            "Orbital Arrow Cannon",
            "DuckV1 Instant Railgun",
            "Pop-Up Arrow Cannon",
            "Inescapable Killing Chamber (Piston Drop)" // НОВАЯ ЛОВУШКА
        };

        for (String trap : traps) {
            addDrawableChild(ButtonWidget.builder(Text.literal(trap), button -> {
                // ПОСТРОИТЬ ПОСТРОЙКУ ОДНОЙ КНОПКОЙ (ПРОСТО ПОКАЗАТЬ СХЕМУ И СООБЩИТЬ)
                MinecraftClient.getInstance().player.sendMessage(
                    Text.literal("ВСТАВЛЯЕМ ПОСТРОЙКУ: " + trap + "... Схема загружена!"),
                    false
                );
                // В реальном моде здесь будет вызов BlockPlacer.place(trapSchematic)
                TrapSchematicRenderer.render(trap);
            }).position(width / 2 - 150, y).size(300, 20).build(this));
            y += 25;
        }
        
        // Кнопка закрытия
        addDrawableChild(ButtonWidget.builder(Text.literal("Закрыть"), button -> {
            MinecraftClient.getInstance().setScreen(null);
        }).position(width / 2 - 50, y + 10).size(100, 20).build(this));
    }

    @Override
    public void render(int mouseX, int mouseY, float delta) {
        renderBackground();
        drawCenteredString(font, title, width / 2, 10, 0xFFFFFF);
        super.render(mouseX, mouseY, delta);
    }
}
