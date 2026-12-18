# Frontier • Provinces

A single-player, seed-based open world. Follow the river out of Saltwater Vale, glide through the windmill course, tame a deer or build a house on a lake. There is no mandatory campaign. The five regions have their own architecture, vegetation and wildlife. Villagers have occupations, trade, take shelter and remember local trouble.

## Linux x86-64

Use a 64-bit Linux desktop with OpenGL 3.3. The installer needs curl, unzip, sha256sum and standard GNU utilities. It checks the versioned archive before extraction, installs under ~/.local and leaves previous releases and saves in place. No sudo needed. [Review the installer](install.sh) before running it.

```sh
curl -fsSL https://github.com/apv022/frontier/releases/download/v0.1.0-alpha.1/install.sh | sh
```

Launch Frontier from Applications or run `~/.local/bin/frontier`. If ~/.local/bin is on PATH, `frontier` works directly. For a portable installation, extract the [Linux archive](https://github.com/apv022/frontier/releases/download/v0.1.0-alpha.1/Frontier-Linux.zip) and run `./Play.sh`.

WASD moves, Space jumps and glides, E interacts, L captures the pointer, V enables drag and edge turning and Esc releases it. H opens help. Use M for the atlas, B for construction, G for free building and F8 for render quality.

## Android

[Download the signed APK](https://github.com/apv022/frontier/releases/download/v0.1.0-alpha.1/Frontier.apk) for arm64-v8a or x86_64. The package minimum is Android 7. A modern Vulkan-capable device is recommended. Older OpenGL ES drivers may fail to render. This alpha has no physical phone performance measurements. First launch and shader preparation can take several minutes on emulators.

Play in landscape. Use the left stick, swipe to look and hold Jump while falling. Tap Menu for saving, building, commands, quality and Actions. Android Back pauses play. World saves are local to the app. Uninstalling can erase them.

## Exploring

[Controls and village coordinates](Controls.txt) include a five-stop tour on seed 814. Try `/tp village`, `/track giant scorpion`, `/weather rain` or `/time night`. The starting valley retains its own houses. Outlying villages use five regional plans with mirrored variants. They share lodge interiors. Streaming can stutter. Distant characters are simulated locally. Back up existing FrontierWilds_02 saves before switching versions. The original fieldbook save directory is separate.

## Build from source

Use Godot 4.8 stable with matching export templates. Import game/project.godot and press F6 on Frontier.tscn or F5 to run the project. The runtime includes GLB models and generated audio.

```sh
cd game
godot --headless --import
godot --path .
mkdir -p ../linux ../android
godot --headless --export-release Linux ../linux/Frontier.x86_64
godot --headless --export-release Android ../android/Frontier.apk
```

Android export requires a configured JDK and Android SDK with platform 36 and build tools 36.1.0. The source preset produces an unsigned APK. Align and sign it with your own private key using zipalign and apksigner. Test independently signed builds on a separate device or use a different package ID to keep an existing installation.

The optional Blender 4.5 scripts in art regenerate the regional models. Run Dwellings.py, Civic.py, Groves.py and Markets.py separately with Blender in background mode. Run Pack.py last, passing model names without extensions after the double dash to bake material colors for the game. For example, `blender -b -P art/Pack.py -- Grove0 Shrub0`. The scripts overwrite generated files, so work on a copy.

## Credits

Frontier uses original game models, generated scenery and synthesized effects. The [Godot engine and third-party notices](LICENSES.txt) apply to their respective components. No additional license is granted here for Frontier code or art.
