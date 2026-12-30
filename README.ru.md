<p align="center"><img src="Assets/readme-banner.png" width="680" alt="CapsCleet — A little touch of light."></p>
<p align="center"><strong>v0.5.17 БЕТА · macOS 26+ · Apple silicon</strong></p>
<p align="center"><a href="Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true"><strong>Скачать DMG ↓</strong></a> · <a href="#установка">Установка</a> · <a href="INSTALL.md#terminal-installation">Терминал</a> · <a href="README.md">English</a></p>

У твоего MacBook есть маленький огонёк, которому явно не хватает внимания.

CapsCleet заставляет индикатор Caps Lock мигать в такт музыке 🟢 Теперь к нему присоединилась и подсветка клавиатуры.

<p align="center"><img src="Assets/screenshot-dark.png" width="244" alt="Тёмная тема"> &nbsp; <img src="Assets/screenshot-light.png" width="244" alt="Светлая тема"></p>

## Что умеет CapsCleet

- **Светомузыка:** индикатор Caps Lock мигает в такт музыке. Клавиша работает как обычно; ВКЛ/ВЫКЛ показывает реальное состояние.
- **Подсветка от печати:** чем быстрее печатаешь, тем ярче клавиатура; в паузах яркость постепенно снижается.
- **Дыхание подсветки:** плавное изменение яркости в паузах с циклом 10 секунд. Работает отдельно или вместе с реакцией на печать.
- **Настройки:** общий предел яркости 10–80%, индикатор дыхания, светлая и тёмная темы, русский и английский языки.

## Установка

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы». Для обновления сначала закрой CapsCleet и выбери «Заменить».
3. Запусти CapsCleet и выбери нужные режимы. Для светомузыки разреши доступ к системному звуку при запросе macOS и включи музыку.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

**Конфиденциальность:** звук и общее число нажатий обрабатываются на твоём Mac. Программа не читает набираемый текст, не записывает звук и не отправляет данные в интернет.

**Бета:** проверено на MacBook Air M3 (macOS 26.6.2). Управление подсветкой зависит от внутреннего интерфейса macOS; другие модели пока не проверены.

<details>
<summary><strong>Установить через терминал (по желанию)</strong></summary>

```sh
installer=$(mktemp -t capscleet-install) && \
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/8690e016cbcf47d5b42da0c07d830bc85f4d449b/install.sh" -o "$installer" && \
/bin/bash "$installer"
```

Выполни команду: CapsCleet установится в «Программы». Установленная копия не заменяется. [Код установщика](https://github.com/videodvoika/CapsCleet/blob/8690e016cbcf47d5b42da0c07d830bc85f4d449b/install.sh).

</details>

[Инструкция по установке](INSTALL.md) · [Безопасность](SECURITY.md)
