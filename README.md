# TOYFRONT

Кооперативная многопользовательская 3D Action-RTS / TPS в low-poly стиле.

Мультяшные звери-солдаты, деревянные форты, отряды NPC и разрушаемое поле боя. **Fight · Build · Upgrade · Together.**

![Key art](docs/art/reference_keyart.png)

**Статус:** этап 1 — фундамент и сетевой скелет.

## Быстрый старт
1. Установите **Godot 4.7.2-stable** (стандартная сборка, не .NET) — https://godotengine.org/download/archive/
2. Установите Git LFS (`git lfs install`) и клонируйте репозиторий.
3. Откройте `project.godot` в Godot (Import → выбрать папку).
4. Тесты: задайте `GODOT_BIN` (путь к исполняемому файлу Godot) и запустите `tools/run_tests.sh` (macOS) или `tools\run_tests.ps1` (Windows).

## Документы
- [GDD](docs/GDD.md) — геймдизайн, анализ концепции, MVP
- [Technical Design](docs/TECHNICAL_DESIGN.md) — архитектура, выбор движка, структура, риски
- [Networking](docs/NETWORKING.md) — сеть и протокол
- [Destruction System](docs/DESTRUCTION_SYSTEM.md) — разрушаемость, строительство, навигация
- [NPC and Squads](docs/NPC_AND_SQUADS.md) — ИИ и отряды
- [Roadmap](docs/ROADMAP.md) · [Backlog](docs/BACKLOG.md) · [Test Plan](docs/TEST_PLAN.md) · [ADR](docs/ADR.md)
- [CLAUDE.md](CLAUDE.md) — инструкции для AI-агента
