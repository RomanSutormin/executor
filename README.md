# TrapMenu Mod (Minecraft 1.21.11 Fabric)

Этот мод добавляет в игру меню с кучей ловушек из интернета. 
При выборе ловушки в меню **одной кнопкой** вставляется постройка, а также отображается её **схема**.

## Новая ловушка: Inescapable Killing Chamber (Piston Drop)
- **Схема**: Падение вниз -> Поршни сбрасывают игрока -> Убийственная камера (смерть)
- **Зоны**:
  - **Зеленый (копать)**: яма 5x5x10
  - **Красный (ствол)**: поршни сверху и снизу, сбрасывающие игрока
  - **Золотой (триггеры)**: плиты давления на входе
  - **Фиолетовый (красное кабель)**: таймер поршней и ловушки
  - **Камуфляж**: блоки, скрывающие камеру

## Особенности
- **Поддержка Minecraft 1.21.11**
- **Fabric Loader 0.19.5+**
- **Fabric API**
- **Загрузка схем (.litematic / .schem)**
- **Меню (клавиша R)** — выбор ловушки и **автоматическая вставка** постройки + отображение схемы
- **Вставка одной кнопкой**: при выборе ловушки в меню постройка автоматически вставляется в мир (симуляция в коде)

## Ловушки из интернета
1. Front Door Drop
2. Loot Chest Trap
3. Crafting Table Trap
4. Sweet Dreams Bed Trap
5. Fake Diamond Mine
6. Powder Snow Pit
7. One-Shot Arrow Railgun
8. Orbital Arrow Cannon
9. DuckV1 Instant Railgun
10. Pop-Up Arrow Cannon
11. 5x1 Flat Ground Trap
12. **Inescapable Killing Chamber (Piston Drop)** — новая

## Сборка и артефакты
Сборка мода выполняется через Gradle (Fabric Loom).
Артефакт будет находиться в `build/libs/trapmenu-1.0.0.jar`.

**Ссылка на артефакт (после сборки):**
[build/libs/trapmenu-1.0.0.jar](/home/user/executor/build/libs/trapmenu-1.0.0.jar)

## Установка
1. Установите Fabric Loader 0.19.5+ и Fabric API для 1.21.11
2. Положите `trapmenu-1.0.0.jar` в `.minecraft/mods/`
3. Положите схемы в `.minecraft/schematics/`
4. В игре нажмите **R**, выберите ловушку — постройка вставится, схема появится

## Лицензия
MIT
