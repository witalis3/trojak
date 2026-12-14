# tools/sloeber — konfiguracja Sloebera (tylko podgląd kodu)

Sloeber 4.4.3 (Eclipse CDT, Windows) jest w tym projekcie **tylko
przeglądarką kodu**. Buduje wyłącznie `./build.sh` (arduino-cli + `-mrelax`);
Sloeber nie potrafi podać tej flagi, a jego własne budowanie zapisuje artefakty
do `Release/` i nadpisuje `.cproject`/`.sproject`.

## Pliki projektu (commitowane)

| Plik | Rola |
|---|---|
| `.project` | projekt Eclipse + linki: `core/core`, `core/variant` (MightyCore 3.1.0) i `libraries/*` |
| `.cproject` | include paths bibliotek, `sourceEntries` z wykluczeniem `build|Release|...` (bez tego CDT indeksuje kopie źródeł z `build/` i zgłasza `multiple definition`) |
| `.sproject` | płytka `32` (ATmega32), `clock=16MHz_external` |
| `sloeber.ino.cpp` | wygenerowany „spinacz” `.ino` z prototypami funkcji; bez niego CDT parsuje każdy `.ino` osobno i zgłasza `was not declared in this scope` |
| `tools/sloeber/language.settings.xml` | **źródło prawdy** dla `.settings/language.settings.xml` (ten katalog jest w `.gitignore` i Sloeber go przepisuje) |

`sloeber.ino.cpp` jest w repo, bo bez budowania w Sloeberze nikt by go nie
wygenerował. Został sprawdzony przez `avr-g++ -fsyntax-only` na pełnym
zestawie prototypów (0 błędów). Jeśli Sloeber go przegeneruje (building jest
wyłączony, więc nie powinien) — przywróć: `git checkout -- sloeber.ino.cpp`.

## Wymagania po stronie Windows

- Sloeber 4.4.3 w `D:\Sloeber443`.
- Rdzeń **MightyCore 3.1.0** widziany przez Sloebera. W tej instalacji
  Sloeber 4.4.3 nie miał go wcale (`arduinoPlugin/packages` zawierało tylko
  `arduino`), dlatego 2026-12-14:
  - skopiowano `hardware/avr/3.1.0` z Arduino IDE
    (`C:\Users\witol\AppData\Local\Arduino15\packages\MightyCore`) do
    `D:\Sloeber443\arduinoPlugin\packages\MightyCore\hardware\avr\3.1.0`,
  - skopiowano narzędzie `tools/avrdude/8.0-arduino.1` (do wgrywania;
    `avrocd-tools` pominięto — nieużywane przy podglądzie),
  - dopisano URL MCUdude do
    `D:\Sloeber443\configuration\.settings\io.sloeber.arduino.prefs`
    (lista `Manager jsons`) i skopiowano
    `package_MCUdude_MightyCore_index.json` do `arduinoPlugin\`.
  Po restarcie Sloebera platforma jest widoczna; bez tego projekt pokazywał
  **„no platform”**. Alternatywnie: dodać URL w Boards Managerze
  (`https://mcudude.github.io/MightyCore/package_MCUdude_MightyCore_index.json`)
  i zainstalować MightyCore 3.1.0 z GUI.

### Po instalacji platformy

1. Zamknij Sloebera (`File → Exit`) i uruchom ponownie — listę platform
   Sloeber skanuje przy starcie.
2. Otwórz projekt `trojak`; dekorator „no platform” powinien zniknąć.
3. `Project → Properties → Arduino`: Platform = **MightyCore 3.1.0**,
   Board = **ATmega32**, Clock = **External 16 MHz**.
4. `Project → C/C++ Index → Rebuild`, potem sprawdź `Problems` (filtr C/C++).
- Biblioteki w `C:\Users\witol\Documents\Arduino\libraries`: `Bounce2`,
  `FrequencyTimer2`, `LCDMenuLib` (wersja **2.1.5**, z podniesionymi limitami
  `_LCDML_DISP_cfg_max_rows >= 7`), `I2C-Master-Library`, `PDQ_GFX`,
  `PDQ_ILI9341`.
- Workspace Sloebera z projektem `trojak` dopisanym przez `U:` (mapowanie
  `\\wsl.localhost\Ubuntu`).

## Przywrócenie ustawień indeksera

Zamknij Sloebera, potem z Linuksa:

```bash
mkdir -p .settings
cp tools/sloeber/language.settings.xml .settings/language.settings.xml
cp tools/sloeber/org.eclipse.core.resources.prefs .settings/org.eclipse.core.resources.prefs
```

`org.eclipse.core.resources.prefs` ustawia kodowanie projektu na **UTF-8**
(komentarze i menu są po polsku); bez tego Eclipse na Windowsie może użyć
domyślnego kodowania systemowego.

Plik zawiera provider `Arduino Compiler Settings` z **literalną** ścieżką do
`avr-g++.exe` (zamiast `${COMMAND}`) oraz flagi `-mmcu=atmega32 -DF_CPU=...`
i `-D__IN_ECLIPSE__`. Dzięki temu CDT sam odczytuje wbudowane ścieżki avr-gcc
(`avr/include`, `lib/gcc/avr/7.3.0/include`, `.../include-fixed`) nawet gdy
projekt nigdy nie był budowany w Sloeberze. Bez tego `Print.h` (a więc
`lcd.print()`, `Serial.print()`) nie powstaje w indeksie i pojawia się
~200 fałszywych błędów `Method 'print' could not be resolved`.

Po podmianie: `Project → C/C++ Index → Rebuild`. Kontrola: `Problems`
(filtr C/C++) jest pusty, a `F3` na `lcd.print` prowadzi do `Print.h`.

## Zasady, żeby Sloeber nie psuł repo

- **`Project → Build Automatically` wyłączone** — buduje tylko `./build.sh`.
- Przy otwarciu Sloeber dopisuje do `.project` linki bibliotek znalezionych
  w sketchbooku (u nas m.in. `libraries/I2C` i `libraries/LCDMenuLib-2.1.4`,
  duplikaty `I2C.h`/`LCDMenuLib.h`) i dokłada ich include paths do
  `.cproject`. Są one **za** właściwymi ścieżkami, a w `sourceEntries`
  wykluczone (`libraries/I2C|libraries/LCDMenuLib-2.1.4`), więc indeks
  używa `I2C-Master-Library` i patchowanego `LCDMenuLib/src`.
- Sloeber przy otwarciu/zapisie potrafi przepisać `.cproject`/`.sproject`.
  Jeśli `git status` pokaże je zmienione bez powodu:
  `git checkout -- .cproject .sproject`.
- `Release/` (artefakty Sloebera) i `.settings/` nie są commitowane.

## Edycja plików w Sloeberze (przez `U:`)

Sloeber jest pełnym edytorem, więc technicznie można w nim tworzyć i zmieniać
pliki (także `README.md`) — kodowanie projektu jest ustawione na UTF-8.
Praktyczne zasady:

- **Kod i skrypty edytuj z Linuksa** (OpenCode/edytor w WSL); Sloeber traktuj
  jako podglądarkę. Zapis przez `U:`/`\\wsl.localhost` jest wolny, a Eclipse
  nie widzi zmian zrobionych po stronie Linuksa do czasu `F5` (Refresh).
- **Nie twórz w Sloeberze plików wykonywalnych** (`*.sh`): plik utworzony
  z Windows dostaje `644` (sprawdzone 2026-12-14), a zapis przez Eclipse
  (temp + rename) może zgubić bit `+x` także w istniejącym `build.sh`.
  Po sesji: `git diff --summary` — jeśli pojawi się `mode change 100755 =>
  100644`, zrób `chmod +x build.sh`.
- Końcówki linii: Eclipse zapisuje CRLF, ale `.gitattributes`
  (`* text=auto eol=crlf`) normalizuje je do LF w repo — to nie zaśmieca
  diffa. Nowe pliki też obejmuje ta reguła.
- Po sesji w Sloeberze sprawdź `git status`. Jeśli Sloeber przepisał
  `.cproject`, `.sproject` albo `sloeber.ino.cpp` bez powodu:
  `git checkout -- .cproject .sproject sloeber.ino.cpp`.
- Nowy plik `.cpp`/`.c`/`.h`/`.ino` w katalogu szkicu wystarczy utworzyć —
  `arduino-cli`/`build.sh` bierze wszystkie pliki z katalogu. `README.md`
  i inne pliki nietechniczne nie wpływają na build.

## Gdyby zmieniła się wersja toolchainu w Sloeberze

Sprawdź katalog `D:\Sloeber443\arduinoPlugin\packages\arduino\tools\avr-gcc\`
i podmień `7.3.0-atmel3.6.1-arduino7` w `parameter` providera. Sam build
(`build.sh`) tego pliku nie używa.
