# Build CapsCleet from source / Сборка из исходников

This is for developers only. Users should [download the DMG](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true) and follow [the installation guide](INSTALL.md).

Документ для разработчиков. Для установки готового приложения используй [DMG](Downloads/CapsCleet-0.5.17-beta-macos-arm64.dmg?raw=true) и [инструкцию](INSTALL.md).

Requires Apple silicon and the macOS 26 SDK (Xcode or Command Line Tools).

```sh
git clone https://github.com/videodvoika/CapsCleet.git
cd CapsCleet
bash build.sh "$HOME/Applications/CapsCleet.app"
open "$HOME/Applications/CapsCleet.app"
```

The build is locally ad-hoc signed, not notarized. The script will not overwrite an existing app. Do not disable macOS security protections.


The local self-tests cover beat detection, Caps Lock state, typing response, brightness limits and the independent breathing cycle. Keyboard brightness uses an internal macOS interface and is tested on MacBook Air M3.
