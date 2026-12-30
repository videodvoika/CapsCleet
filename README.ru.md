<p align="center"><img src="Assets/social-preview.png" width="560" alt="CapsCleet — A little touch of light."></p>
<p align="center"><strong>v0.5.16 БЕТА · macOS 26+ · Apple silicon</strong></p>
<p align="center"><a href="Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true"><strong>Скачать DMG ↓</strong></a> · <a href="#установка">Установка</a> · <a href="INSTALL.md#terminal-installation">Терминал</a> · <a href="README.md">English</a></p>

У твоего MacBook есть маленький огонёк, которому явно не хватает внимания.

CapsCleet заставляет индикатор Caps Lock мигать в такт музыке 🟢

<p align="center"><img src="Assets/screenshot-dark.png" width="244" alt="Тёмная тема"> &nbsp; <img src="Assets/screenshot-light.png" width="244" alt="Светлая тема"></p>

## Что умеет CapsCleet

- **Светомузыка:** индикатор мигает в такт музыке.
- **Caps Lock:** клавиша работает как обычно. Статус ON/OFF показывает, включён ли верхний регистр.
- **Оформление:** светлая и тёмная темы.

## Установка

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы». Для обновления сначала закрой CapsCleet и выбери «Заменить».
3. Запусти CapsCleet и разреши запись системного звука. Включи музыку, а если режим Beat mode выключен, включи его.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

**Безопасность:** приложение обрабатывает звук на твоём Mac, не записывает его и не отправляет в интернет. Микрофон и перехват нажатий клавиш не используются. При проверке исходников и сборки пароли, токены, ключи доступа и критичные уязвимости не обнаружены.

**Совместимость:** протестировано на MacBook Air M3 с macOS 26.6.2. Другие модели Mac пока не тестировались.

<details>
<summary><strong>Установить через терминал (по желанию)</strong></summary>

```sh
installer=$(mktemp -t capscleet-install) && \
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh" -o "$installer" && \
/bin/bash "$installer"
```

Выполни команду: CapsCleet установится в «Программы». Установленная копия не заменяется. [Код установщика](https://github.com/videodvoika/CapsCleet/blob/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh).

</details>

[Инструкция по установке](INSTALL.md) · [Безопасность](SECURITY.md)
