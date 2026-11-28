package com.arenamod.trapmenu.render;

import net.minecraft.client.MinecraftClient;
import net.minecraft.text.Text;
import net.minecraft.util.math.BlockPos;

public class TrapSchematicRenderer {
    // Схемы ловушек (цветовые зоны: копать, ствол, триггеры, красное кабель, камуфляж)
    public static void render(String trapName) {
        MinecraftClient client = MinecraftClient.getInstance();
        if (client.player == null) return;

        BlockPos pos = client.player.getBlockPos().add(0, -1, 0);
        
        // Логика "одной кнопки" — в реальном моде будет BlockPlacer или SchematicLoader
        // Здесь мы выводим схему в чат и визуализируем (симуляция)
        client.player.sendMessage(
            Text.literal("Схема '" + trapName + "' загружена! Постройка вставлена в " + pos.toShortString()),
            false
        );

        // СПЕЦИАЛЬНАЯ СХЕМА: Inescapable Killing Chamber (Падение, поршни, смерть)
        if (trapName.equals("Inescapable Killing Chamber (Piston Drop)")) {
            client.player.sendMessage(
                Text.literal("СХЕМА: Падение вниз -> Поршни сбрасывают -> Inescapable Killing Chamber (смерть)"),
                false
            );
            // Зоны:
            // Зеленый (копать): яма 5x5x10
            // Красный (ствол): поршни сверху и снизу
            // Золотой (триггеры): плиты давления
            // Фиолетовый (красное кабель): таймер поршней
            // Камуфляж: блоки сверху
            client.player.sendMessage(
                Text.literal("Зоны: [Зеленый] Копать яму | [Красный] Поршни сброса | [Золотой] Плиты | [Фиолетовый] Редстоун | [Камуфляж] Кровля"),
                false
            );
        } else {
            client.player.sendMessage(
                Text.literal("Схема '" + trapName + "' отрисована в точке " + pos.toShortString()),
                false
            );
        }
    }
}
