# MenuClock

[English](README.md)

一款原生 macOS 菜单栏世界时钟。可以离线搜索城市，所有设置都保存在本机。

## 安装

从 [发布页](https://github.com/Bit-Part-Young/MenuClock/releases) 下载 arm64 压缩包，解压后将 MenuClock.app 拖入「应用程序」。需要 Apple 芯片和 macOS 13 或更高版本。发布包使用本地临时签名，未经 Apple 公证，macOS 可能会阻止打开。

如需自行构建，请先安装 Xcode 命令行工具，在项目根目录运行 `./build.sh`，然后打开 `build/MenuClock.app`。

## 设置时钟

1. 点击菜单栏时间，进入「设置 → 世界时钟 → 添加城市」。点击城市名称可重命名，拖动可调整顺序。
2. 在「菜单栏显示」中选择仅本地时间、仅第二时钟或同时显示。双时钟模式下可指定时间与日期基准。例如，`LOS 10:01 (−1 天) · TAI 02:01` 表示洛杉矶当地仍是台北的前一天。
3. 按需设置时间格式、日期、分隔符和时钟顺序。在「通用」中可选择跟随系统、简体中文或英语。

此版本使用独立的应用标识符，原版偏好设置不会自动迁移。

## 来源与许可

本项目基于 [satsdisco/MenuClock](https://github.com/satsdisco/MenuClock) 修改，沿用 [MIT 许可证](LICENSE)。此版本专注于世界时钟，移除了日历、会议和天气功能。

城市数据 © [GeoNames](https://www.geonames.org/)，依据 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 使用。内置城市表选取并合并了 cities5000 和 admin1CodesASCII 的部分字段，按人口降序排列。
