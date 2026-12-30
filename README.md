<p align="center"><img src="Assets/readme-banner.png" width="680" alt="CapsCleet — A little touch of light."></p>
<p align="center"><strong>v0.5.18 BETA · macOS 26+ · Apple silicon</strong></p>
<p align="center"><img src="Assets/screenshot-light.png" width="244" alt="Light theme, English"> &nbsp; <img src="Assets/screenshot-dark.png" width="244" alt="Тёмная тема, русский"></p>

<details name="language" open>
<summary><strong>English</strong></summary>

[**Download DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true) · [Installation](INSTALL.md)

Your MacBook has a little light that deserves more attention.

CapsCleet makes its Caps Lock LED dance to the music. 🟢

- **Beat mode:** the Caps Lock LED blinks to music while the key works normally.
- **Your style:** light and dark themes, English and Russian.
- **Updates:** checks GitHub for releases automatically or on request. New releases are offered in the app after two hours. The Update button opens the official release for installation.

## Installation

**macOS 26+ · Apple silicon**

1. [**Download DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true).
2. Open the DMG and drag CapsCleet to Applications. Quit the old version first and choose Replace when updating.
3. Open CapsCleet, allow access to system audio when prompted, and play music.

> **First launch:** if macOS cannot verify the app, continue only if you trust your download. [Apple's guide](https://support.apple.com/en-us/102445).

**Beta:** tested on MacBook Air M3 (macOS 26.6.2). This release controls only the Caps Lock LED.

**Version note:** 0.5.18 is recommended. In 0.5.17, keyboard lighting may not return after inactivity. Typing glow and breathing are temporarily removed while we work on compatibility.

**Privacy:** audio is processed locally. No microphone, recording, key logging or audio uploads. Update checks fetch public GitHub release metadata only.

<details>
<summary><strong>Install via Terminal (optional)</strong></summary>

```sh
installer=$(mktemp -t capscleet-install) &&
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/refs/tags/v0.5.18-beta/install.sh" -o "$installer" &&
/bin/bash "$installer"
```

[View installer](https://github.com/videodvoika/CapsCleet/blob/v0.5.18-beta/install.sh). Existing installations are preserved; use the DMG to replace an older version.

</details>

[Installation](INSTALL.md) · [Security](SECURITY.md)

</details>

<details name="language">
<summary><strong>Русский</strong></summary>

[**Скачать DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true) · [Установка](INSTALL.md)

Подари своему MacBook немного внимания. 🟢

CapsCleet заставляет индикатор Caps Lock мигать в такт музыке.

- **Светомузыка:** индикатор мигает, клавиша работает как обычно.
- **Настройки:** светлая и тёмная темы, русский и английский.
- **Обновления:** проверка новых релизов автоматически или по кнопке. Новый релиз появляется в приложении через два часа. Кнопка «Обновить» открывает официальный релиз для установки.

## Установка

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true).
2. Открой DMG и перетащи CapsCleet в «Программы». При обновлении закрой старую версию и выбери «Заменить».
3. Запусти CapsCleet, разреши доступ к системному звуку при запросе macOS и включи музыку.

> **Первый запуск:** если macOS не может проверить приложение, продолжай, только если доверяешь скачанному файлу. [Инструкция Apple](https://support.apple.com/ru-ru/102445).

**Бета:** проверено на MacBook Air M3 (macOS 26.6.2). В этой версии только светомузыка Caps Lock.

**Примечание:** рекомендуем 0.5.18. В 0.5.17 после простоя может не включиться штатная подсветка клавиатуры. Усиление от печати и дыхание временно убраны; работаем над совместимостью.

**Конфиденциальность:** звук обрабатывается локально. Микрофон не используется, звук и текст не записываются и не передаются. Для проверки обновлений приложение получает только публичные сведения о релизах GitHub.

<details>
<summary><strong>Установить через терминал (по желанию)</strong></summary>

```sh
installer=$(mktemp -t capscleet-install) &&
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/refs/tags/v0.5.18-beta/install.sh" -o "$installer" &&
/bin/bash "$installer"
```

[Код установщика](https://github.com/videodvoika/CapsCleet/blob/v0.5.18-beta/install.sh). Для обновления уже установленной версии используй DMG.

</details>

[Установка](INSTALL.md) · [Безопасность](SECURITY.md)

</details>
