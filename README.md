<p align="center">
  <img src="MenuClock/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="104" alt="MenuClock">
</p>
<h1 align="center">MenuClock</h1>
<p align="center">A native macOS menu bar clock with two time zones and day differences.</p>
<p align="center">
  <a href="https://github.com/Bit-Part-Young/MenuClock/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/Bit-Part-Young/MenuClock?label=release"></a>
  <a href="https://github.com/Bit-Part-Young/MenuClock/actions/workflows/build.yml"><img alt="Build" src="https://github.com/Bit-Part-Young/MenuClock/actions/workflows/build.yml/badge.svg?branch=main"></a>
  <img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-333333">
  <img alt="Apple silicon" src="https://img.shields.io/badge/Apple_silicon-arm64-555555">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>
<p align="center"><a href="README_zh.md">简体中文</a></p>

## Install

Download the DMG from [Releases](https://github.com/Bit-Part-Young/MenuClock/releases), open it and move MenuClock.app to Applications. The build requires Apple silicon and macOS 13 or later. It uses an ad hoc signature and has no Apple notarization. macOS may block the downloaded app.

To build locally with Xcode Command Line Tools, run `./build.sh` from the repository root and open `build/MenuClock.app`. Run `./build/package_dmg.sh` to create the disk image.

## Set up your clocks

1. Click the menu bar time and open **Settings → World Clocks → Add City**. Rename or drag cities to reorder them.
2. Under **Menu Bar Display**, show local time, a secondary clock or both. With both visible, choose which clock sets the date and the time differences. For example, `LOS 10:01 (−1d) · TAI 02:01` means Los Angeles is one day behind Taipei.
3. Set the time format, date, separator and clock order. Under **General**, choose English, Simplified Chinese or Follow System.
4. In **General**, choose Light, Dark or Follow System. **Check for Updates** contacts GitHub only when you click it. City search works offline. No telemetry.

This fork uses its own app identifier. Preferences from the original app are separate.

## Credits

Forked from [satsdisco/MenuClock](https://github.com/satsdisco/MenuClock) under the [MIT license](LICENSE). This version focuses on clocks and removes calendar, meeting and weather integrations.

City data © [GeoNames](https://www.geonames.org/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The bundled table combines selected fields from cities5000 and admin1CodesASCII, sorted by population.
