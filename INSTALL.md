# Installation / Установка

[**CapsCleet 0.5.15 beta · Download DMG / Скачать DMG ↓**](Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg?raw=true)

## English

**macOS 26+ · Apple silicon**

1. [**Download DMG ↓**](Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg?raw=true).
2. Open the downloaded file and drag CapsCleet to Applications.
3. Open CapsCleet and allow system audio recording. Play music and enable Beat mode if it is off.

> **First launch:** if macOS shows a warning, click **Done** to dismiss the warning. Continue only if you trust the downloaded app. Go to **System Settings → Privacy & Security**, find CapsCleet and select **Open Anyway**. [Apple's guide](https://support.apple.com/en-us/102445). Apple has not verified this build yet.

## Русский

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы».
3. Запусти CapsCleet и разреши запись системного звука. Включи музыку, а если режим Beat mode выключен, включи его.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

## Terminal installation

Optional: install directly into Applications. / Установка напрямую в «Программы» через терминал.

```sh
(
  set -e
  app="/Applications/CapsCleet.app"
  if [ -e "$app" ]; then
    echo "CapsCleet is already installed."
    exit 0
  fi
  tmp=$(mktemp -d)
  trap 'hdiutil detach "$tmp/mount" >/dev/null 2>&1 || true; rm -f "$tmp/CapsCleet.dmg"; rmdir "$tmp/mount" "$tmp" 2>/dev/null || true' EXIT
  mkdir "$tmp/mount"
  curl -fL "https://github.com/videodvoika/CapsCleet/raw/refs/tags/v0.5.15-beta/Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg" -o "$tmp/CapsCleet.dmg"
  printf '%s  %s\n' '12a744e7abe8ab70d9a9a79dd624f456a7694d161547ec4f788f13b6876939b4' "$tmp/CapsCleet.dmg" | shasum -a 256 -c -
  hdiutil attach -nobrowse -readonly -mountpoint "$tmp/mount" "$tmp/CapsCleet.dmg" >/dev/null
  codesign --verify --deep --strict "$tmp/mount/CapsCleet.app"
  ditto "$tmp/mount/CapsCleet.app" "$app"
  codesign --verify --deep --strict "$app"
  echo "Installed: $app"
)
```

Open CapsCleet from Applications and follow the first-launch instructions above. / Запусти CapsCleet из «Программ» и следуй инструкции первого запуска выше.

## Beta & privacy / Бета и безопасность

Tested on MacBook Air M3, macOS 26.6.2. Audio is processed locally: no recording, microphone, keystroke logging or uploads. Code and release checks found no embedded credentials or critical issues. The LED uses an internal macOS HID service that may change. Other Macs, sleep/wake, output changes and unexpected termination are not fully verified. Beat mode stops automatically after 15 minutes; switch it on again to continue. If audio fails, check system audio permission and restart the Mac if necessary.

Приложение протестировано на MacBook Air M3 с macOS 26.6.2. Звук обрабатывается на компьютере, не записывается и не отправляется в интернет. Микрофон не нужен; приложение не перехватывает нажатия клавиш. При проверке исходников и сборки пароли, токены, ключи доступа и критичные уязвимости не обнаружены. Управление индикатором зависит от внутреннего механизма macOS. Другие модели Mac, сон и пробуждение, смена устройства вывода звука и аварийное завершение пока не проверены полностью. Через 15 минут режим светомузыки автоматически отключается; его можно включить снова. Если светомузыка не работает, проверь разрешение на запись системного звука; при необходимости перезагрузи Mac.

[Developer documentation / Документация для разработчиков](BUILD.md)
