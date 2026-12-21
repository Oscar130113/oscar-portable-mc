# Oscar 便携 MC（Horizon Rust 离线版 U 盘启动器）

把 Minecraft 装进 U 盘：插入即用、离线免登录、存档自动备份。提供 **极速（直读 U 盘）/ 中等（复制到本地盘）/ 图形仪表盘** 三种启动方式。

## 三种启动方式

| 入口 | 说明 | 实测（i5 + 机械盘 + 64GB 杂牌 U 盘） |
|---|---|---|
| `启动-faster.cmd` | 极速模式：直接读 U 盘运行，不复制、不启动极域解控；直接拉起游戏客户端 | 约 6–7 秒到主菜单 |
| `启动-中等.cmd` | 中等模式：把游戏复制解压到本地盘（D 盘优先）再启动，可选自动拉起极域解控 | 热启动约 18 秒；首次约 3.5 分钟 |
| `启动-仪表盘.cmd` | WinForms 图形控制台：开关设置 + 一键启动 + 工具按钮 | 见下 |

## 仪表盘

- 启动模式：极速启动 / 中等启动，一键启动
- 中等模式选项：自动启动极域解控、启动前恢复存档、后台每 30 秒备份存档
- 极速模式选项：启动前从备份恢复存档、后台每 30 秒写回备份
- 工具：仅启动极域解控、打开存档备份、打开极速目录、清理本地缓存、重新准备极速模式

设置即时保存到 `OscarMC\config.ini`（也可用记事本直接改）：

```ini
medium_jiyu=1
medium_restore=1
medium_sync=1
fast_restore=1
fast_sync=1
```

## 目录结构

```
启动-faster.cmd            极速启动入口
启动-中等.cmd              中等启动入口
启动-仪表盘.cmd            仪表盘入口
README.txt                 U 盘内使用说明（原样拷贝）
OscarMC\
  config.ini               仪表盘设置
  dashboard.ps1            仪表盘主程序（PowerShell WinForms）
  dash.vbs                 静默启动仪表盘
  pick.ps1                 逐盘写入测试，选出可写的本地盘（D→E→F→G）
  getcfg.ps1               读取 config.ini 输出 KEY=VALUE 供批处理读取
  deploy.ps1               中等模式：复制游戏包 + 解压 + 进度条
  extract_shard.ps1        极速模式：解压到 U 盘（可断点续传）
  prep_fast.cmd            重新准备极速模式
  sync_saves.cmd           后台存档同步（每 30 秒镜像到 U 盘）
  seed\                    默认 options.txt / horizon-graphics.txt
  fast\                    极速模式数据（home + gamehome，运行后生成）
```

## 未包含在本仓库的二进制文件

以下文件体积大或属第三方，需自行放入 `OscarMC\`：

| 文件 | 说明 |
|---|---|
| `horizon-launcher.exe` | [Horizon Offline Launcher](https://github.com/gerdaroot/Horizon-Offline-Launcher)（Rust 重构的 Minecraft 26.3 离线启动器） |
| `payload.zip` | 由 Horizon 准备好的 `home` 目录压缩包（`versions\nightly-*` + `settings.json`） |
| `极域解控（jiyutainer).exe` | 可选，极域电子教室解控工具（中等模式第 [5/5] 步复制到 `X:\A\` 并运行） |

## 工作方式

- **选盘**：`pick.ps1` 对 D/E/F/G 逐盘做写测试，选第一个可写的；工作目录为 `X:\OscarMC`，解控目录为 `X:\A`。
- **中等模式**：`deploy.ps1` 把 `payload.zip`（约 772MB，31948 个文件）复制到本地并解压（带字节/条目进度条），写 `.installed` 标记；之后启动只需检查标记。存档在本地 `X:\OscarMC\gamehome\saves`，后台每 30 秒镜像到 U 盘 `saves_backup\saves`。
- **极速模式**：`extract_shard.ps1` 把 `payload.zip` 一次性解压到 `OscarMC\fast\home`（完成标志 `fast\shard0.ok`）；之后直接启动 `fast\home\run\<hash>\game\horizon-client.exe --resources ...`，绕过启动器每次在 U 盘复制 138MB 运行目录的慢步骤。
- **存档共用**：极速模式启动前用 robocopy 从 `saves_backup\saves` 同步较新文件，运行中每 30 秒写回；与中等模式共用同一套存档。

## 注意

- 不需要登录账号、不需要联网、不需要 Java；启动器本身不弹 UAC。
- 中等模式首次使用需在本地盘根目录创建 `OscarMC` 与 `A` 文件夹；若普通用户对盘根无写权限，脚本会自动落到可写盘（如 F）。
- U 盘根目录的 `.cmd` 与 `OscarMC\prep_fast.cmd` 为 GBK 编码，PowerShell 脚本为 UTF-8 (BOM)。
- 极速模式全新 `gamehome` 首次启动可能出现一次「Welcome to Minecraft! … Narrator」提示，点 Continue 后不再出现。
- 极域解控若需要管理员权限加载驱动，请右键以管理员身份运行。
