# Installation / Установка

[**CapsCleet 0.5.16 beta · Download DMG / Скачать DMG ↓**](Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true)

## English

**macOS 26+ · Apple silicon**

1. [**Download DMG ↓**](Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true).
2. Open the downloaded file and drag CapsCleet to Applications. To update, quit CapsCleet first and choose Replace.
3. Open CapsCleet and allow system audio recording. Play music and enable Beat mode if it is off.

> **First launch:** if macOS shows a warning, click **Done** to dismiss the warning. Continue only if you trust the downloaded app. Go to **System Settings → Privacy & Security**, find CapsCleet and select **Open Anyway**. [Apple's guide](https://support.apple.com/en-us/102445). Apple has not verified this build yet.

## Русский

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.16-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы». Для обновления сначала закрой CapsCleet и выбери «Заменить».
3. Запусти CapsCleet и разреши запись системного звука. Включи музыку, а если режим Beat mode выключен, включи его.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

## Terminal installation

Optional: install directly into Applications. Existing installations are preserved; use the DMG to update. / Установка в «Программы» через терминал. Для обновления используй DMG.

```sh
installer=$(mktemp -t capscleet-install) && \
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh" -o "$installer" && \
/bin/bash "$installer"
```

[View installer / Код установщика](https://github.com/videodvoika/CapsCleet/blob/6cbcdc5e1f4df4b41d22c85c4ea1625900ef801f/install.sh). Open CapsCleet from Applications. / Запусти CapsCleet из «Программ».

## Beta & privacy / Бета и безопасность

Tested on MacBook Air M3, macOS 26.6.2. Audio is processed locally: no recording, microphone, keystroke logging or uploads. Code and release checks found no embedded credentials or critical issues. The LED uses an internal macOS HID service that may change. Other Macs, sleep/wake, output changes and unexpected termination are not fully verified. If audio fails, check system audio permission and restart the Mac if necessary.

Приложение протестировано на MacBook Air M3 с macOS 26.6.2. Звук обрабатывается на компьютере, не записывается и не отправляется в интернет. Микрофон не нужен; приложение не перехватывает нажатия клавиш. При проверке исходников и сборки пароли, токены, ключи доступа и критичные уязвимости не обнаружены. Управление индикатором зависит от внутреннего механизма macOS. Другие модели Mac, сон и пробуждение, смена устройства вывода звука и аварийное завершение пока не проверены полностью. Если светомузыка не работает, проверь разрешение на запись системного звука; при необходимости перезагрузи Mac.

[Developer documentation / Документация для разработчиков](BUILD.md)
