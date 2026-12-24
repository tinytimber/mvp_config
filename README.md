# mpv-lazy 个人配置备份 (`portable_config`)

基于 `mpv-lazy` 的个人 `portable_config` 备份，包含配置文件、着色器、字体、VapourSynth 脚本与自定义 Lua 脚本（已通过 `.gitignore` 排除本地缓存与播放记录）。

## 自定义功能与快捷键

- **鼠标操作**（`input_uosc.conf`）
  - 左键单击画面：暂停 / 播放
  - 左键双击画面：切换全屏 / 窗口
  - 右键：打开 uosc 菜单
- **倍速与快进**（`scripts/hold_speed.lua`）
  - 短按 `→`：快进 5 秒
  - 长按 `→`（≥ 0.25s）：2 倍速播放，松开自动恢复原倍速
- **全屏控制**（`input_uosc.conf`）
  - `q`：进入全屏
  - `e`：退出全屏
- **字幕位置微调**（`scripts/sub_move.lua`）
  - `w` / `s`：字幕上移 / 下移
  - `a` / `d`：字幕左移 / 右移（支持 23 档平滑居中与左右偏移，重启自动记忆）
- **断点续播与字幕记忆**（`mpv.conf`、`scripts/reopen_last.lua`、`scripts/remember_subs.lua`）
  - 直接启动 mpv 时自动打开上次播放的视频并回到上次进度
  - 同目录异名字幕自动加载（`sub-auto = all`）
  - 自动记忆跨目录手动拖入/导入的外挂字幕、选中轨、字幕延迟及位置

## 恢复方式

将本仓库克隆到 `mpv-lazy` 安装目录下作为 `portable_config` 即可：

```powershell
git clone https://github.com/unfallingsnow/mvp_config.git "C:\Program Files\mpv-lazy\portable_config"
```

> 若放在 `C:\Program Files` 下，请确保对 `portable_config` 目录授予当前用户写入权限，以便保存播放进度与缓存：
> ```powershell
> icacls "C:\Program Files\mpv-lazy\portable_config" /grant "${env:USERNAME}:(OI)(CI)M" /T
> ```
