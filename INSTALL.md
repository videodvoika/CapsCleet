# Installation / Установка

[**CapsCleet 0.5.18 beta · Download DMG / Скачать DMG ↓**](Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg?raw=true)

## English

**macOS 26+ · Apple silicon**

1. Download the DMG. Open it and drag CapsCleet to Applications.
2. If updating, quit CapsCleet first and choose Replace.
3. Open CapsCleet, allow system audio access when prompted, and play music.

**First launch:** if macOS displays a message that Apple could not verify CapsCleet, for the DMG downloaded from this repository, go to **System Settings → Privacy & Security → Open Anyway**, then confirm. [Apple’s guide](https://support.apple.com/en-us/102445).

The app checks for updates. The Update button opens the download page.

## Русский

**macOS 26+ · Apple silicon**

1. Скачай DMG, открой его и перетащи CapsCleet в «Программы».
2. При обновлении сначала закрой CapsCleet и выбери «Заменить».
3. Запусти приложение, разреши доступ к системному звуку при запросе macOS и включи музыку.

**Первый запуск:** если macOS сообщит, что Apple не смогла проверить CapsCleet, для DMG, скачанного из этого репозитория, открой **Системные настройки → Конфиденциальность и безопасность → Всё равно открыть** и подтверди запуск. [Инструкция Apple](https://support.apple.com/ru-ru/102445).

Приложение проверяет наличие новых версий. Кнопка «Обновить» открывает страницу скачивания.

## Terminal installation / Установка через терминал

```sh
installer=$(mktemp -t capscleet-install) &&
curl -fsSL "https://raw.githubusercontent.com/videodvoika/CapsCleet/refs/tags/v0.5.18-beta/install.sh" -o "$installer" &&
/bin/bash "$installer"
```

[View installer / Код установщика](https://github.com/videodvoika/CapsCleet/blob/v0.5.18-beta/install.sh). Existing installations are preserved; use the DMG to update. / Для обновления установленной версии используй DMG.

## Version note / Примечание о версии

🟠 Use 0.5.18. In 0.5.17, keyboard lighting may be temporarily blocked after inactivity. Quit CapsCleet, then close and reopen the lid or restart your Mac.

🟠 Рекомендуем 0.5.18. В 0.5.17 подсветка клавиатуры может временно заблокироваться после простоя. Закрой CapsCleet, затем закрой и открой крышку MacBook или перезагрузи компьютер.

[Security / Безопасность](SECURITY.md) · [Developer documentation / Для разработчиков](BUILD.md)
