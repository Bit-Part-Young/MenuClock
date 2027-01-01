# MenuClock

[简体中文](README_zh.md)

A native macOS menu bar clock for comparing time zones. City search works offline and your settings stay on your Mac.

## Install

Download the arm64 ZIP from [Releases](https://github.com/Bit-Part-Young/MenuClock/releases), unzip it and move MenuClock.app to Applications. The build requires Apple silicon and macOS 13 or later. It uses an ad hoc signature and has no Apple notarization. macOS may block the downloaded app.

To build locally with Xcode Command Line Tools, run `./build.sh` from the repository root and open `build/MenuClock.app`.

## Set up your clocks

1. Click the menu bar time and open **Settings → World Clocks → Add City**. Rename or drag cities to reorder them.
2. Under **Menu Bar Display**, show local time, a secondary clock or both. With both visible, choose which clock sets the date and the time differences. For example, `LOS 10:01 (−1d) · TAI 02:01` means Los Angeles is one day behind Taipei.
3. Set the time format, date, separator and clock order. Under **General**, choose English, Simplified Chinese or Follow System.

This fork uses its own app identifier. Preferences from the original app are separate.

## Credits

Forked from [satsdisco/MenuClock](https://github.com/satsdisco/MenuClock) under the [MIT license](LICENSE). This version focuses on clocks and removes calendar, meeting and weather integrations.

City data © [GeoNames](https://www.geonames.org/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The bundled table combines selected fields from cities5000 and admin1CodesASCII, sorted by population.
