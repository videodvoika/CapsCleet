<p align="center"><img src="Assets/social-preview.png" width="560" alt="CapsCleet — A little touch of light."></p>
<p align="center"><strong>v0.5.15 БЕТА · macOS 26+ · Apple silicon</strong></p>
<p align="center"><a href="Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg?raw=true"><strong>Скачать DMG ↓</strong></a> · <a href="#установка">Установка</a> · <a href="INSTALL.md#terminal-installation">Терминал</a> · <a href="README.md">English</a></p>

У твоего MacBook есть маленький огонёк, которому явно не хватает внимания. CapsCleet заставляет индикатор Caps Lock мигать в такт музыке. Без микрофона и хаоса с регистром.

<p align="center"><img src="Assets/screenshot-dark.png" width="244" alt="Тёмная тема"> &nbsp; <img src="Assets/screenshot-light.png" width="244" alt="Светлая тема"></p>

## Что умеет CapsCleet

- **Светомузыка:** индикатор мигает в такт басам музыки.
- **Caps Lock:** клавиша работает как обычно. Статус ON/OFF показывает, включён ли верхний регистр.
- **Оформление:** светлая и тёмная темы.

## Установка

**macOS 26+ · Apple silicon**

1. [**Скачай DMG ↓**](Downloads/CapsCleet-0.5.15-beta-macos-arm64.dmg?raw=true).
2. Открой скачанный файл и перетащи CapsCleet в папку «Программы».
3. Запусти CapsCleet и разреши запись системного звука. Включи музыку, а если режим Beat mode выключен, включи его.

> **Первый запуск:** если macOS не даёт открыть приложение, нажми **«Готово»** в окне предупреждения. Продолжай, только если скачал приложение с этой страницы и доверяешь разработчику. В разделе **Системные настройки → Конфиденциальность и безопасность** найди CapsCleet и нажми **«Всё равно открыть»**. [Инструкция Apple](https://support.apple.com/ru-ru/102445). Apple пока не проверяла эту сборку.

**Безопасность:** приложение обрабатывает звук на твоём Mac, не записывает его и не отправляет в интернет. Микрофон и перехват нажатий клавиш не используются. При проверке исходников и сборки пароли, токены, ключи доступа и критичные уязвимости не обнаружены.

**Совместимость:** протестировано на MacBook Air M3 с macOS 26.6.2. Другие модели Mac пока не тестировались.

<details>
<summary><strong>Установить через терминал (по желанию)</strong></summary>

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

Скопируй весь блок в терминал. CapsCleet установится в «Программы», не заменяя уже установленную копию. Запусти приложение и разреши запись системного звука, если macOS попросит.

</details>

[Инструкция по установке](INSTALL.md) · [Безопасность](SECURITY.md)
