package com.arenamod.trapmenu.gui;

import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.text.Text;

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
            "5x1 Flat Ground Trap"
        };

        for (String trap : traps) {
            addDrawableChild(ButtonWidget.builder(Text.literal(trap), button -> {
                // Показать схему ловушки
                MinecraftClient.getInstance().player.sendMessage(
                    Text.literal("Показываем схему: " + trap),
                    false
                );
                // Здесь будет код загрузки и отображения .schem/.litematic
                // TrapSchematicRenderer.render(trap);
            }).position(width / 2 - 100, y).size(200, 20).build(this));
            y += 25;
        }
    }

    @Override
    public void render(int mouseX, int mouseY, float delta) {
        renderBackground();
        drawCenteredString(font, title, width / 2, 10, 0xFFFFFF);
        super.render(mouseX, mouseY, delta);
    }
}
