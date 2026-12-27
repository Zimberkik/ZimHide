# Zim Hide (Meteor-аддон)

Аддон для **Meteor Client 26.3** (сборка «Meteor 26.3», Minecraft 26.3 / Fabric).
Добавляет один модуль **Zim Hide** в стандартную вкладку **Render**.

## Что делает

Две независимые галочки в настройках модуля:

| Галочка | Что делает |
|---|---|
| `скрыть-чат` | Чат не рисуется на экране во время игры. Но по **T** или **/** открывается обычный экран чата — там история и ввод видны как всегда. Сообщения продолжают приходить и копиться. |
| `скрыть-сайдбар` | Не рисуется сайдбар (таблица счёта) справа. |

Модуль выключен по умолчанию — включается как любой модуль Meteor
(ПКМ по названию в меню Modules → Render, или `.toggle zim-hide` в чате).

## Как это сделано

Рендер HUD в 26.3 идёт через `Gui.extractRenderState` → `Hud.extractRenderState`,
а внутри `Hud` есть отдельные приватные методы:

- `extractChat(GuiGraphicsExtractor, DeltaTracker)` — рисует чат в HUD;
- `extractScoreboardSidebar(GuiGraphicsExtractor, DeltaTracker)` — рисует сайдбар.

Миксин `com.zim.hide.mixin.HudMixin` вешает `@Inject(HEAD, cancellable)` на оба и
отменяет их, если модуль активен и соответствующая галочка включена.

Экран чата (`ChatScreen.extractRenderState`) рисует историю **сам**, поэтому при
нажатии T или / чат на месте — HUD-версия просто не рисуется.

## Сборка

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1
```

- Компилятор: **JDK 25** (Meteor 26.3 собран под Java 25, javac 21 его классы не читает).
- Компиляция идёт напрямую `javac` против:
  - `PrismLauncher\libraries\com\mojang\minecraft\26.3\minecraft-26.3-client.jar`
  - `instances\Meteor 26.3\minecraft\mods\meteor-client-26.3-*.jar` (+ orbit из `META-INF/jars`)
- Результат: `build\zim-hide-1.0.0.jar`, он же сразу копируется в
  `instances\Meteor 26.3\minecraft\mods` (старые версии zim-hide удаляются).

Иконка аддона рисуется кодом: `tools\make-icon.ps1` → `src\main\resources\assets\zim-hide\icon.png`
(128×128, пузырь чата + полоски сайдбара + красная перечёркивающая черта).

## Файлы

```
build.ps1                     сборка + установка в инстанс
tools/make-icon.ps1           генерация иконки (System.Drawing)
src/main/java/com/zim/hide/
  ZimHideAddon.java           точка входа (entrypoint meteor)
  modules/ZimHide.java        модуль + две галочки
  mixin/HudMixin.java         отмена отрисовки чата и сайдбара
src/main/resources/
  fabric.mod.json
  zim-hide.mixins.json
  assets/zim-hide/icon.png
```

## Версия

1.0.0 — 23.12.2026
## Лицензия

MIT — делай что хочешь, только сохраняй копирайт. См. [LICENSE](LICENSE).
