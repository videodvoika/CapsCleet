<p align="center"><img src="Assets/social-preview.png" width="560" alt="CapsCleet — A little touch of light."></p>
<p align="center"><strong>v0.5.16 BETA · macOS 26+ · Apple silicon</strong></p>
<p align="center"><a href="Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true"><strong>Download DMG / Скачать ↓</strong></a> · <a href="INSTALL.md">Installation / Установка</a> · <a href="INSTALL.md#terminal-installation">Terminal / Терминал</a></p>
<p align="center"><img src="Assets/screenshot-dark.png" width="244" alt="Dark theme / Тёмная тема"> &nbsp; <img src="Assets/screenshot-light.png" width="244" alt="Light theme / Светлая тема"></p>

<details name="language" open>
<summary><strong>English</strong></summary>

Your MacBook has a little light that deserves more attention.

CapsCleet makes its Caps Lock LED dance to the music 🟢

## One little light, three tricks

- **Beat mode:** the Caps Lock LED and the app's dot blink in time with your music.
- **Caps Lock:** no CAPS drama. The LED pulses in either state; ON/OFF shows the real typing state.
- **Themes:** light or dark, your call.

## Installation

**macOS 26+ · Apple silicon**

1. [**Download DMG ↓**](Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true).
2. Open the downloaded file and drag CapsCleet to Applications. To update, quit CapsCleet first and choose Replace.
3. Open CapsCleet and allow system audio recording. Play music and enable Beat mode if it is off.

> **First launch:** if macOS shows a warning, click **Done** to dismiss the warning. Continue only if you trust the downloaded app. Go to **System Settings → Privacy & Security**, find CapsCleet and select **Open Anyway**. [Apple's guide](https://support.apple.com/en-us/102445). Apple has not verified this build yet.

**Privacy:** audio stays on your Mac. No microphone, keystroke logging or uploads. Source and build checks found no embedded credentials or critical issues.

**Beta:** tested on MacBook Air M3 (macOS 26.6.2). Other Mac models are not yet verified.

<details>
<summary><strong>Install via Terminal (optional)</strong></summary>

```sh
installer=$(mktemp -t capscleet-install) && \
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh" -o "$installer" && \
/bin/bash "$installer"
```

Run the command to install CapsCleet in Applications. Existing copies are preserved. [View the installer](https://github.com/videodvoika/CapsCleet/blob/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh).

</details>

[Installation guide](INSTALL.md) · [Security](SECURITY.md)

</details>

<details name="language">
<summary><strong>Русский</strong></summary>

У твоего MacBook есть маленький огонёк, которому явно не хватает внимания.

CapsCleet заставляет индикатор Caps Lock мигать в такт музыке 🟢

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

</details>
