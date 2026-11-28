package com.arenamod.trapmenu.schematics;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

public class TrapSchematicManager {
    // Список схем ловушек из интернета
    public static List<String> getTrapSchematics() {
        List<String> traps = new ArrayList<>();
        traps.add("Front Door Drop");
        traps.add("Loot Chest Trap");
        traps.add("Crafting Table Trap");
        traps.add("Sweet Dreams Bed Trap");
        traps.add("Fake Diamond Mine");
        traps.add("Powder Snow Pit");
        traps.add("One-Shot Arrow Railgun");
        traps.add("Orbital Arrow Cannon");
        traps.add("DuckV1 Instant Railgun");
        traps.add("Pop-Up Arrow Cannon");
        traps.add("5x1 Flat Ground Trap");
        return traps;
    }

    public static File getSchematicFile(String trapName) {
        // Поиск файла .schem или .litematic в .minecraft/schematics/
        // Например: .minecraft/schematics/Front_Door_Drop.schem
        return new File(".minecraft/schematics/" + trapName.replace(" ", "_") + ".schem");
    }
}
