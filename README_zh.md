<p align="center">
  <img src="MenuClock/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="104" alt="MenuClock">
</p>
<h1 align="center">MenuClock</h1>
<p align="center">一款原生 macOS 菜单栏世界时钟，支持双时区和跨日提示。</p>
<p align="center">
  <a href="https://github.com/Bit-Part-Young/MenuClock/releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/Bit-Part-Young/MenuClock?label=release"></a>
  <a href="https://github.com/Bit-Part-Young/MenuClock/actions/workflows/build.yml"><img alt="Build" src="https://github.com/Bit-Part-Young/MenuClock/actions/workflows/build.yml/badge.svg?branch=main"></a>
  <img alt="macOS 13+" src="https://img.shields.io/badge/macOS-13%2B-333333">
  <img alt="Apple silicon" src="https://img.shields.io/badge/Apple_silicon-arm64-555555">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>
<p align="center"><a href="README.md">English</a></p>

## 安装

从 [发布页](https://github.com/Bit-Part-Young/MenuClock/releases) 下载 DMG，打开后将 MenuClock.app 拖入「应用程序」。需要 Apple 芯片和 macOS 13 或更高版本。发布包使用本地临时签名，未经 Apple 公证，macOS 可能会阻止打开。

如需自行构建，请先安装 Xcode 命令行工具，在项目根目录运行 `./build.sh`，然后打开 `build/MenuClock.app`。运行 `./build/package_dmg.sh` 可生成磁盘映像。

## 设置时钟

1. 点击菜单栏时间，进入「设置 → 世界时钟 → 添加城市」。点击城市名称可重命名，拖动可调整顺序。
2. 在「菜单栏显示」中选择仅本地时间、仅第二时钟或同时显示。双时钟模式下可指定时间与日期基准。例如，`LOS 10:01 (−1 天) · TAI 02:01` 表示洛杉矶当地仍是台北的前一天。
3. 按需设置时间格式、日期、分隔符和时钟顺序。在「通用」中可选择跟随系统、简体中文或英语。
4. 在「通用」中选择浅色、深色或跟随系统。只有点击「检查更新」时才会连接 GitHub。城市搜索离线运行，应用不收集使用数据。

此版本使用独立的应用标识符，原版偏好设置不会自动迁移。

## 来源与许可

本项目基于 [satsdisco/MenuClock](https://github.com/satsdisco/MenuClock) 修改，沿用 [MIT 许可证](LICENSE)。此版本专注于世界时钟，移除了日历、会议和天气功能。

城市数据 © [GeoNames](https://www.geonames.org/)，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 使用。内置城市表选取并合并了 cities5000 和 admin1CodesASCII 的部分字段，按人口降序排列。
