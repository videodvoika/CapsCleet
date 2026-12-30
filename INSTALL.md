# Installation / Установка

[**CapsCleet 0.5.17 beta · Download DMG / Скачать DMG ↓**](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true)

## English

**macOS 26+ · Apple silicon**

1. [**Download DMG ↓**](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true).
2. Open the downloaded file and drag CapsCleet to Applications. To update, quit CapsCleet first and choose Replace.
3. Open CapsCleet and choose one or more modes. For Beat mode, allow system audio recording when prompted and play music.

> **First launch:** if macOS shows a warning, click **Done** to dismiss the warning. Continue only if you trust the downloaded app. Go to **System Settings → Privacy & Security**, find CapsCleet and select **Open Anyway**. [Apple's guide](https://support.apple.com/en-us/102445). Apple has not verified this build yet.

## Русский

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы». Для обновления сначала закрой CapsCleet и выбери «Заменить».
3. Запусти CapsCleet и выбери нужные режимы. Для светомузыки разреши доступ к системному звуку при запросе macOS и включи музыку.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

## Terminal installation

Optional: install directly into Applications. Existing installations are preserved; use the DMG to update. / Установка в «Программы» через терминал. Для обновления используй DMG.

```sh
installer=$(mktemp -t capscleet-install) && \
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/8690e016cbcf47d5b42da0c07d830bc85f4d449b/install.sh" -o "$installer" && \
/bin/bash "$installer"
```

[View installer / Код установщика](https://github.com/videodvoika/CapsCleet/blob/8690e016cbcf47d5b42da0c07d830bc85f4d449b/install.sh). Open CapsCleet from Applications. / Запусти CapsCleet из «Программ».

## Beta & privacy / Бета и безопасность

Tested on MacBook Air M3, macOS 26.6.2. Audio and aggregate typing activity are processed locally. No microphone, audio recording, typed text capture or network uploads. The app uses internal macOS interfaces for the LED and keyboard backlight; behavior on other Macs, sleep/wake and forced termination is not fully verified. Stopping the keyboard effects normally restores the original brightness. If it does not, adjust Keyboard Brightness in Control Centre.

Проверено на MacBook Air M3 с macOS 26.6.2. Звук и общее число нажатий обрабатываются локально; приложение не читает набираемый текст, не записывает звук и не отправляет данные. Для индикатора и подсветки используются внутренние интерфейсы macOS. Другие модели Mac, сон и аварийное завершение пока проверены не полностью. При обычном выключении режимов исходная яркость восстанавливается. При необходимости её можно вернуть вручную в Пункте управления.

[Developer documentation / Документация для разработчиков](BUILD.md)
