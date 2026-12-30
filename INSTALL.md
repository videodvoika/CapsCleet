# Installation / Установка

[**CapsCleet 0.5.18 beta · Download DMG / Скачать DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true)

## English

**macOS 26+ · Apple silicon**

1. Download the DMG. Open it and drag CapsCleet to Applications.
2. If updating, quit CapsCleet first and choose Replace.
3. Open CapsCleet, allow system audio access when prompted, and play music.

If macOS cannot verify the app, continue only if you trust the file. See [Apple's guide](https://support.apple.com/en-us/102445).

The app checks GitHub for updates. After two hours from release publication, the Update button opens the official release for manual installation.

## Русский

**macOS 26+ · Apple silicon**

1. Скачай DMG, открой его и перетащи CapsCleet в «Программы».
2. При обновлении сначала закрой CapsCleet и выбери «Заменить».
3. Запусти приложение, разреши доступ к системному звуку при запросе macOS и включи музыку.

Если macOS не может проверить приложение, продолжай, только если доверяешь файлу. [Инструкция Apple](https://support.apple.com/ru-ru/102445).

Приложение проверяет обновления на GitHub. Спустя два часа после публикации релиза кнопка «Обновить» открывает официальный релиз для установки.

## Terminal installation / Установка через терминал

```sh
installer=$(mktemp -t capscleet-install) &&
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/refs/tags/v0.5.18-beta/install.sh" -o "$installer" &&
/bin/bash "$installer"
```

[View installer / Код установщика](https://github.com/videodvoika/CapsCleet/blob/v0.5.18-beta/install.sh). Existing installations are preserved; use the DMG to update. / Для обновления установленной версии используй DMG.

## Version note / Примечание о версии

Use 0.5.18 instead of 0.5.17: the typing and breathing effects may prevent the keyboard backlight from waking after inactivity. Quit CapsCleet, close and reopen the lid, and restart if necessary.

Рекомендуем 0.5.18 вместо 0.5.17: эффекты подсветки от печати и дыхания могут заблокировать её после простоя. Закрой CapsCleet, закрой и открой крышку MacBook; при необходимости перезагрузись.

[Security / Безопасность](SECURITY.md) · [Developer documentation / Для разработчиков](BUILD.md)
