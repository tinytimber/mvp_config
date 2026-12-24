# mpv-lazy 完整备份与个人配置 (`mvp_config`)

基于 `mpv-lazy`（`mpv v0.41.0`）的个人备份仓库。  
本仓库同时提供 **Git 源码式配置备份** 与 **GitHub Releases 整包压缩档**，方便按不同场景快速下载。

---

## 一、按需下载指南

前往右侧（或上方）的 **[Releases 发布页面](https://github.com/tinytimber/mvp_config/releases/latest)** 按需求选择下载：

| 你的需求 | 推荐下载 | 说明 |
| :--- | :--- | :--- |
| **换新电脑 / 重装系统，解压即用** | `mpv-lazy-full.zip` | **完整绿色免安装版**：包含 `mpv.exe` 主程序、Python 与 VapourSynth 补帧运行环境、`yt-dlp`、文件关联工具，以及全部已配置好的 `portable_config`（不含个人播放记录与缓存）。 |
| **已有 `mpv-lazy`，只同步个人设置** | `portable_config.zip`（或直接 `git clone`） | **仅配置与脚本包**：解压覆盖到你的 `mpv-lazy\portable_config` 即可，体积小、更新快。 |
| **只需要某一个单独功能（如长按 2 倍速）** | 直接在仓库浏览下载对应文件 | 进入下方 `scripts/`、`input_uosc.conf`、`mpv.conf` 按需取用单个文件即可。 |

---

## 二、整包目录与各文件作用说明

### 1. `mpv-lazy-full.zip` 根目录文件（完整包）

| 文件 / 目录 | 作用说明 | 是否必需 |
| :--- | :--- | :--- |
| `mpv.exe` / `mpv.com` | mpv 播放器主程序（GUI 版 / 命令行调试版） | 必需 |
| `umpv.exe` | 单实例启动辅助程序（多次打开视频复用同一窗口） | 可选 |
| `yt-dlp.exe` | 在线视频解析工具，支持直接播放 B站 / YouTube 等网络链接 | 可选（播网络流需要） |
| `portable_config/` | **核心个人配置目录**（所有快捷键、设置、脚本、着色器、字体都在这里） | 必需 |
| `installer/` | Windows 文件关联与模式脚本：`mpv-register.bat`（注册视频关联）、`mpv-unregister.bat`（取消关联）、`umpv-install.bat`（单实例关联）、测试/纯净/跑分模式脚本 | 可选（用于设默认播放器） |
| `vs-plugins/`、`vs-coreplugins/`、`vs-scripts/` | VapourSynth 实时补帧与 AI 滤镜插件（含 MVTools、RIFE / ONNX Runtime、Akarin 等） | 可选（不用补帧可删） |
| `Lib/`、`Scripts/`、`python314.*`、`*.pyd` | 嵌入式 Python 3.14 运行环境，供 VapourSynth 补帧脚本使用 | 可选（随补帧功能） |
| `7z.exe` / `7z.dll` | 内置 7-Zip 工具 | 可选 |
| `mpv_manual.pdf` | mpv 官方离线手册 | 参考文档 |
| `*.dll`（`vcruntime*` / `msvcp*` / `libcrypto*` 等） | 运行库依赖 | 必需 |

> **说明**：打包时已自动排除 `portable_config/_cache/`（本机电影路径记录、进度缓存、着色器缓存）、`saved-props.json`、`*.bak` 和 `.git/`，不会包含个人观看隐私。

---

### 2. `portable_config/` 核心配置文件

| 文件 | 作用说明 |
| :--- | :--- |
| `mpv.conf` | **主配置文件**：渲染后端（`gpu-next`）、硬解（`auto-copy`）、OSD 外观、默认锐化着色器、`sub-auto = all`（自动加载同目录异名字幕）、`watch-later-options`（记忆进度、音轨、主/副字幕、字幕延迟与字幕位置） |
| `input_uosc.conf` | **快捷键与右键菜单配置**：包含全部自定义键位（单击暂停、长按 `→` 2 倍速、`w/a/s/d` 调字幕位置、`q/e` 全屏控制、着色器与补帧快捷键等） |
| `profiles.conf` | **条件自动预设**：速度上下限保护、高帧率/变速自动切换音画同步、低码率自动去色带、HDR 通用色调映射、短视频/播放超 90% 自动跳过进度保存 |
| `script-opts.conf` | **脚本参数配置**：`uosc` 界面样式与媒体类型过滤、`thumb_engine` 进度条缩略图引擎、`save_global_props` 全局音量/静音记忆等 |
| `menu.conf` | Windows 原生右键菜单定义（`Ctrl+右键` 呼出） |
| `.gitignore` | Git 备份忽略规则（排除 `_cache/`、`saved-props.json`、`*.bak` 等本地运行时文件） |

---

### 3. `portable_config/scripts/` 脚本说明

#### 自定义新增脚本（核心体验增强）
| 脚本 | 作用说明 | 依赖/关联配置 |
| :--- | :--- | :--- |
| `hold_speed.lua` | **长按右方向键 2 倍速**：短按 `→` 保持快进 5 秒；长按 `→`（≥ 0.25 秒）进入 2 倍速播放并显示 OSD 提示，松开或切窗口失焦后自动恢复原倍速 | `input_uosc.conf` 中 `RIGHT` 绑定 |
| `reopen_last.lua` | **空载启动自动续播**：记录上次播放的视频路径到 `_cache/last_played.txt`；直接双击打开 `mpv.exe` 时自动打开上次看的电影并配合 `watch_later` 回到上次进度；双击具体视频文件时不干扰 | `mpv.conf` 中 `idle = yes` 与 `save-position-on-quit = yes` |
| `remember_subs.lua` | **外挂字幕自动记忆**：按视频路径记录手动拖入或菜单导入的外挂字幕文件（含跨目录字幕）与主/副字幕选中状态到 `_cache/saved_subs.json`，重启后自动重新挂载且不重复加载 | 配合 `mpv.conf` 中 `sub-auto = all` |
| `sub_move.lua` | **WASD 调整字幕位置**：`w`/`s` 调整垂直位置（`sub-pos`），`a`/`d` 联动 `sub-align-x` 与 `sub-margin-x` 实现居中与左右共 23 档平滑移动，支持长按连续调节且重启保留 | `input_uosc.conf` 中 `w/a/s/d` 绑定 |

#### `mpv-lazy` 自带脚本
| 脚本 / 目录 | 作用说明 |
| :--- | :--- |
| `uosc/` | 现代化播放器 UI 界面（进度条、控制栏、右键菜单、播放列表、音轨/字幕切换面板） |
| `thumb_engine/` | 鼠标悬停进度条时的视频预览缩略图生成引擎 |
| `input_plus.lua` | 增强快捷键工具集（画中画、音轨合并、章节跳过、按键名测试等） |
| `save_global_props.lua` | 全局属性持久化（默认记住退出前的音量与静音状态） |

---

### 4. `portable_config/` 其他资源目录

| 目录 | 作用说明 |
| :--- | :--- |
| `shaders/` | GPU 画面增强着色器集合：`QCOM_SGEDS`（默认开启的主缩放锐化）、`Anime4K`（动画重建/放大）、`Ani4Kv2/AniSD ArtCNN`、`FSRCNNX`、`NNEDI3`、`ESRGAN k7 Anime`、`Adaptive_sharpen`，可在播放器内用 `Ctrl+1` ~ `Ctrl+0` 随时开关 |
| `fonts/` | 内置字体：`LXGWWenKaiMonoLite-Regular.ttf`（霞鹜文楷等宽字幕字体）及 `uosc` 界面图标字体 |
| `vs/` | VapourSynth 补帧与 AI 滤镜预设脚本（`MEMC_MVT_LQ`、`MEMC_RIFE_DML`、`MEMC_DRBA_DML`、`MIX_UAI_DML`），可通过右键菜单或快捷键切换 |

---

## 三、常用自定义快捷键速查

| 按键 | 功能 |
| :--- | :--- |
| `鼠标左键单击` / `Space` | 暂停 / 播放 |
| `鼠标左键双击` | 切换全屏 / 窗口 |
| `q` / `e` | 进入全屏 / 退出全屏 |
| `鼠标右键` | 打开 uosc 功能菜单 |
| `→` 短按 / 长按 | 短按快进 5 秒 / 长按 2 倍速播放（松开恢复） |
| `←` | 后退 5 秒 |
| `↑` / `↓` | 音量 +5% / -5%（`-` / `=` 可进行 ±1% 微调） |
| `w` / `s` / `a` / `d` | 字幕上移 / 下移 / 左移 / 右移 |
| `z` / `x` | 字幕时间轴提前 / 延迟 100ms |
| `[` / `]` | 切换播放倍速（1 / 1.2 / 1.5 / 2） |
| `Ctrl+1` ~ `Ctrl+0` / `` Ctrl+` `` | 开关各着色器 / 清空着色器 |

---

## 四、安装与恢复步骤

### 方式 1：使用完整包（推荐新电脑）
1. 在 [Releases](https://github.com/tinytimber/mvp_config/releases/latest) 下载 `mpv-lazy-full.zip` 并解压到任意普通目录（**推荐放到非系统目录**，如 `D:\Software\mpv-lazy`，无需额外权限配置）。
2. 如需设为系统默认视频播放器，以管理员身份运行 `installer\mpv-register.bat`。
3. 直接双击 `mpv.exe` 即可使用。

> 若解压到 `C:\Program Files\mpv-lazy`，请用**管理员 PowerShell** 为 `portable_config` 授予当前用户写入权限，否则播放进度与字幕记录无法保存：
> ```powershell
> icacls "C:\Program Files\mpv-lazy\portable_config" /grant "${env:USERNAME}:(OI)(CI)M" /T
> ```

### 方式 2：仅恢复配置文件
已有 `mpv-lazy` 时，可下载 `portable_config.zip` 覆盖原 `portable_config` 目录，或使用 Git 克隆：
```powershell
git clone https://github.com/tinytimber/mvp_config.git "你的mpv路径\portable_config"
```
