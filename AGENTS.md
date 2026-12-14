# AGENTS.md

Firmware for the "Trojak" HF transceiver: ATmega32 @ 16 MHz, Si5351 synthesizer
(VFO/BFO/CWO), ILI9341 TFT, rotary encoder, and a Yack iambic CW keyer. It is a
flat Arduino sketch; the primary file is `trojak.ino`.

## Build / verify

- No Makefile, PlatformIO, CI, lint, or tests. Verification = a successful compile.
- `./build.sh` wraps the compile: it checks MightyCore, libraries, and the
  `LCDMenuLib` patch, builds into `build/`, writes `build/trojak.hex` /
  `build/trojak.eep`, and prints `avr-size`. `--clean` rebuilds from scratch.
  Uploading is done outside the script with AVRDUDESS (Windows).
- Target is ATmega32 at 16 MHz. Stock `arduino:avr` has no ATmega32 board;
  install MCUdude MightyCore, and select External 16 MHz. `main.ino` also
  hard-codes `F_CPU 16000000UL`, so keep the clock at 16 MHz.
- With all dependencies installed, or without `build.sh`, compile from the repo
  root:

  ```sh
  arduino-cli compile \
    --fqbn "MightyCore:avr:32:clock=16MHz_external" \
    --build-property "compiler.c.elf.extra_flags=-mrelax" .
  ```

  `-mrelax` is required on current library versions: without it the binary is
  33074 bytes and fails; with it the verified result is 32308/32384 bytes
  (99% flash) and 1663/2048 bytes RAM (81%; the compiler warns about low
  memory). There is essentially no headroom, so every added feature or optional
  flag must free space elsewhere and be re-checked for size.
- Arduino IDE caveat: it cannot pass `-mrelax`, and the MightyCore version
  matters. With MightyCore 2.2.2 the default is "LTO disabled" (`32.menu.LTO.Os`
  is listed first) and the sketch does not fit: 35062 bytes vs a 32256-byte
  limit. Setting Tools > LTO > "LTO enabled" gives 32150/32256 bytes. MightyCore
  3.1.0 defaults to LTO enabled (`Os_flto` first) and raises the limit to 32384
  bytes. With the same sketchbook libraries the LTO build is 32150 bytes in both
  core versions, while the non-LTO 2.2.2 build is ~2.9 KB larger.
- Library installs:
  - `arduino-cli lib install Bounce2 FrequencyTimer2 LCDMenuLib@2.1.5`
  - `I2C` (Wayne Truchsess `I2C.h` master library, global `I2c`, not `Wire`)
    from https://github.com/DSSCircuits/I2C-Master-Library
  - `PDQ_GFX` and `PDQ_ILI9341` are the two subfolders of
    https://github.com/XarkLabs/PDQ_GFX_Libs (v1.1.5)
  - `SPI` and `EEPROM` ship with the core.
- The installed `LCDMenuLib.h` must be patched: set
  `_LCDML_DISP_cfg_max_rows` to at least 7 (`_LCDML_DISP_cfg_max_string_length`
  must stay >= 20). The `#error`s at the end of `trojak.ino` enforce this. It
  expects the legacy `LCDML_DISP_*` / `LCDML_BACK_*` API; LCDMenuLib2 is not a
  drop-in replacement.
- `PDQ_ILI9341_config.h` carries local compatibility defines required by
  PDQ_GFX 1.1.5: `ILI9341_MOSI_PIN`/`ILI9341_SCLK_PIN` (D5/D7 on the ATmega32
  standard pinout) and the local color `TROJAK_DARKGREY` (0x7BEF). Do not
  `#define ILI9341_DARKGREY`: some PDQ_ILI9341 versions declare it as an enum
  constant, and the macro then breaks that declaration.

## Sloeber (view-only, Windows)

Sloeber 4.4.3 is used only for code browsing; never build there (it cannot pass
`-mrelax`). Sloeber 4.4.3 in `D:\Sloeber443` originally had no MightyCore
("no platform"); MightyCore 3.1.0 was copied into its
`arduinoPlugin\packages` and the MCUdude index URL added. The project files are
committed: `.project` (linked core/variant
from MightyCore 3.1.0 and the sketchbook libraries), `.cproject` (include paths
plus `sourceEntries` excluding `build|Release|...` so CDT does not index the
duplicate copies from `build/`), `.sproject` (board `32`, clock
`16MHz_external`), and `sloeber.ino.cpp` (generated prototype wrapper; verified
with `avr-g++ -fsyntax-only`). `.settings/language.settings.xml` is gitignored
and rewritten by Sloeber; the canonical copy lives in
`tools/sloeber/language.settings.xml` (literal `avr-g++.exe` path with
`-mmcu=atmega32`, so CDT finds the avr-gcc headers without a build). Restore
with `cp tools/sloeber/language.settings.xml .settings/` while Sloeber is
closed, then rebuild the index. Details: `tools/sloeber/README.md`.

## Configuration switches

- Flags at the top of `trojak.ino` are all off by default: `ENGLISH`
  (English menu text), `KLAWISZE_MOJE` (selects `klawisze_moje.h` pin map),
  `YACK_MEMO` (DWN/ATT/FCW play keyer memories instead of their normal roles),
  `DEBUG` (1200 baud serial logs), `DEBEK` (TFT debug output), `CZAS_PETLI`
  (PD7 toggles every loop for scope timing).
- `USE_OE_MIX` is always defined: `OE1CGS_I2C.ino` is the active Si5351 driver.
  `USE_Si5351Arduino_LIB` and `USE_Si5351_P_LIB` are incomplete alternative
  paths; enabling them requires the extra library and missing struct fields.
- A `DEBUG` build skips `yackinit()`/`yack_loop()`, so keyer behavior there is
  not representative of production.

## Code map

- `trojak.ino` — primary file: `setup()`/`loop()`, EEPROM-backed
  `configuration`, VFO/RIT/split/band state, TFT screens, key dispatch, CD4514
  band switching. Header comment is a hand-maintained changelog; `WERSJA` is
  the hand-edited version string.
- `main.ino` — Yack command mode and callsign training; defines `F_CPU`.
- `yack.ino` / `yack.h` — CW keyer engine. Keyer owns EEPROM addresses 0..303.
- `OE1CGS_I2C.ino` — Si5351 I2C driver (`SetFrequency`, `Set_BFO_Frequency`,
  `simple_set_frequency`, output enables). `oe_setup()`/`oe_loop()` are unused
  debug scaffolding, not called by the sketch.
- `LCDML_CONTROL.ino` — menu backend plus the custom key mapping
  (`_LCDML_CONTROL_cfg == 5`). `LCDML_DISP.ino` renders menus,
  `LCDML_FUNC_DISP.ino` holds the individual menu pages, and
  `LCDML_FUNC_BACKEND.ino` is only a comment template (no code).
- `klawisze.h` / `klawisze_moje.h` — normal-mode button, encoder, and key-code
  maps for two board layouts. Keep both in sync when changing hardware.
- `PDQ_ILI9341_config.h` — the TFT pins actually used. `TFT_DC`/`TFT_CS` in the
  primary sketch are dead defines; changing them has no effect.

## AVR / hardware gotchas

- Pin numbers are raw AVR/MightyCore numbers, not `A0..`. Analog values are read
  by `pomiar(channel)` via direct ADC registers because `SMETR_PIN`, `ODB_PIN`,
  `PAD_PIN`, and `UZAS_PIN` are ADC channels. Do not replace these with
  `analogRead()` or `A2`-style names.
- Band filters go through a CD4514 (BPF A–D + STROBE); `steruj_4514()` includes
  a blocking 50 ms strobe delay.
- Si5351 math uses integer Hz plus `configuration.si_rezonator` (25 MHz nominal,
  menu-adjustable); changing the crystal value shifts both VFO and BFO.
- Preserve the EEPROM layout unless you intend to erase settings: Yack uses
  0..303, while `configuration` is stored from address 512 with magic number 23.
  Changing the `config_t` struct invalidates stored configuration.

## Menu / state conventions

- To add a setup page: add `LCDML_DISP_add(...)`, bump `_LCDML_DISP_cnt`
  (currently 7; it must equal the last menu id), and implement
  `LCDML_DISP_setup/loop/loop_end` in `LCDML_FUNC_DISP.ino`.
- Persist menu changes only by setting `config_dirty = 1`;
  `check_for_dirty_configuration()` writes EEPROM at the end of `loop()`.
- Normal-mode key handling is the `switch` in `loop()`; menu-mode keys are
  handled in `LCDML_CONTROL.ino`.
