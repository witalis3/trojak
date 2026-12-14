#!/usr/bin/env bash
# build.sh — kompilacja Trojaka bez Arduino IDE (Linux / WSL)
#
# Uzycie:
#   ./build.sh                     # kompilacja + HEX/EEP + rozmiar
#   ./build.sh --clean             # pelny rebuild od zera (usuwa build/)
#
# Artefakty ida do build/ (gitignore): trojak.hex, trojak.eep, trojak.ino.elf.
# Wgrywanie nie jest zadaniem tego skryptu — robi to AVRDUDESS w Windows.
#
# Plytka: MightyCore:avr:32 (ATmega32) taktowany zewnetrznym 16 MHz.
# Bez -mrelax firmware sie nie miesci (33074 B > 32384 B), dlatego flaga
# jest wpisana na stale. Arduino IDE nie potrafi jej podac — tam trzeba
# wlaczyc Tools > LTO > "LTO enabled".
#
# EEPROM (Yack 0..303, konfiguracja od adresu 512) przezywa chip erase
# tylko przy hfuse z EESAVE=0, czyli MightyCore: Tools > EEPROM >
# "EEPROM retained" + Burn Bootloader. Samo wgranie flash nie zmienia
# fuse'ow.

set -euo pipefail

FQBN="MightyCore:avr:32:clock=16MHz_external"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
ELF="$BUILD_DIR/trojak.ino.elf"
HEX="$BUILD_DIR/trojak.hex"
EEP="$BUILD_DIR/trojak.eep"

CLEAN=0

while [ $# -gt 0 ]; do
	case "$1" in
		--clean|-c) CLEAN=1 ;;
		-h|--help)  sed -n '2,/^$/p' "$0"; exit 0 ;;
		*) echo "Nieznana opcja: $1 (uzyj --help)" >&2; exit 2 ;;
	esac
	shift
done

# arduino-cli: PATH albo instalacja uzytkownika
if ! command -v arduino-cli >/dev/null 2>&1; then
	export PATH="$HOME/.local/bin:$PATH"
fi
if ! command -v arduino-cli >/dev/null 2>&1; then
	echo "Brak arduino-cli. Instalacja:" >&2
	echo "  curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | sh" >&2
	exit 1
fi

# Rdzen MightyCore (ATmega32); stock arduino:avr nie ma tej plytki.
if ! arduino-cli core list 2>/dev/null | awk '{print $1}' | grep -qx 'MightyCore:avr'; then
	echo "Brak rdzenia MightyCore:avr. Instalacja:" >&2
	echo "  arduino-cli config add board_manager.additional_urls \\" >&2
	echo "    https://mcudude.github.io/MightyCore/package_MCUdude_MightyCore_index.json" >&2
	echo "  arduino-cli core update-index" >&2
	echo "  arduino-cli core install MightyCore:avr" >&2
	exit 1
fi

# Katalogi narzedzi (avr-gcc/avr-objcopy z rdzenia arduino:avr).
DATA_DIR="$(arduino-cli config get directories.data 2>/dev/null || echo "$HOME/.arduino15")"
AVR_GCC_BIN="$(find "$DATA_DIR/packages/arduino/tools/avr-gcc" -maxdepth 2 -name bin -type d 2>/dev/null | head -1)"
if [ -z "$AVR_GCC_BIN" ]; then
	echo "Brak avr-gcc. Instalacja rdzenia:" >&2
	echo "  arduino-cli core install arduino:avr@1.8.6" >&2
	exit 1
fi

# Biblioteki spoza rdzenia — ostrzezenie, kompilacja i tak pokaze brak naglowka.
LIB_DIR="$(arduino-cli config get directories.user 2>/dev/null || echo "$HOME/Arduino")/libraries"
MISSING_LIBS=""
for lib in Bounce2 FrequencyTimer2 LCDMenuLib I2C-Master-Library PDQ_GFX PDQ_ILI9341; do
	[ -d "$LIB_DIR/$lib" ] || MISSING_LIBS="$MISSING_LIBS $lib"
done
if [ -n "$MISSING_LIBS" ]; then
	echo "Uwaga: brak bibliotek w $LIB_DIR:$MISSING_LIBS" >&2
	echo "  arduino-cli lib install Bounce2 FrequencyTimer2 LCDMenuLib@2.1.5" >&2
	echo "  I2C:      https://github.com/DSSCircuits/I2C-Master-Library" >&2
	echo "  PDQ GFX:  https://github.com/XarkLabs/PDQ_GFX_Libs (v1.1.5)" >&2
fi

# LCDMenuLib musi miec podniesione limity (patrz #error w trojak.ino).
LCDML_H="$LIB_DIR/LCDMenuLib/src/LCDMenuLib.h"
if [ -f "$LCDML_H" ]; then
	ROWS="$(sed -n 's/.*_LCDML_DISP_cfg_max_rows[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$LCDML_H" | head -1)"
	SLEN="$(sed -n 's/.*_LCDML_DISP_cfg_max_string_length[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$LCDML_H" | head -1)"
	if { [ -n "$ROWS" ] && [ "$ROWS" -lt 7 ]; } ||
	   { [ -n "$SLEN" ] && [ "$SLEN" -lt 20 ]; }; then
		echo "Niespatchowany LCDMenuLib w $LCDML_H" >&2
		echo "  wymagane: _LCDML_DISP_cfg_max_rows >= 7" >&2
		echo "            _LCDML_DISP_cfg_max_string_length >= 20" >&2
		echo "  obecnie:  rows=${ROWS:-?}, string_length=${SLEN:-?}" >&2
		exit 1
	fi
fi

if [ "$CLEAN" = "1" ]; then
	echo "Czyszczenie $BUILD_DIR ..."
	rm -rf "$BUILD_DIR"
fi

echo "Kompilacja ($FQBN) ..."
# -mrelax jest obowiazkowe: bez niego linker przekracza 32384 B.
arduino-cli compile \
	--fqbn "$FQBN" \
	--warnings none \
	--build-property "compiler.c.elf.extra_flags=-mrelax" \
	--build-path "$BUILD_DIR" \
	"$PROJECT_DIR"

# arduino-cli robi .elf i .hex obok siebie; kopiujemy HEX/EEP pod stala nazwa.
echo "Generowanie HEX/EEP ..."
"$AVR_GCC_BIN/avr-objcopy" -O ihex -R .eeprom "$ELF" "$HEX"
"$AVR_GCC_BIN/avr-objcopy" -O ihex -j .eeprom --set-section-flags=.eeprom=alloc,load \
	--change-section-lma .eeprom=0 --no-change-warnings "$ELF" "$EEP" 2>/dev/null || true

echo
"$AVR_GCC_BIN/avr-size" -C --mcu=atmega32 "$ELF"

echo
echo "Do AVRDUDESS: build/trojak.hex (flash), build/trojak.eep (EEPROM, zwykle pusty)."
