# Security / Безопасность

## English

CapsCleet processes system audio locally. It does not record audio, use a microphone, log typing or upload audio. Update checks request public metadata from the official GitHub repository without credentials. They never execute remote scripts or install downloaded code.

If you find a security issue, [contact the developer](https://github.com/videodvoika/CapsCleet/issues) to request a private reporting channel. Do not post confidential information publicly.

## Русский

Звук обрабатывается локально. CapsCleet не записывает аудио, не использует микрофон, не читает набираемый текст и не отправляет аудио. Для проверки обновлений приложение получает публичные сведения из официального репозитория GitHub без ключей доступа. Оно не выполняет скачанный код и не устанавливает обновление автоматически.

Если обнаружишь проблему безопасности, [свяжись с разработчиком](https://github.com/videodvoika/CapsCleet/issues), чтобы сообщить о ней конфиденциально.

<details>
<summary><strong>Verify the DMG / Проверка скачанного файла (по желанию)</strong></summary>

Compare the file fingerprint with the [published SHA-256](Downloads/SHA256SUMS.txt). / Сравни контрольную сумму скачанного файла с [опубликованной SHA-256](Downloads/SHA256SUMS.txt).

```sh
shasum -a 256 "$HOME/Downloads/CapsCleet-0.5.18-beta-macos-arm64.dmg"
```
</details>
