Oscar 便携 MC（Horizon Rust 离线版） 三种启动方式
================================================

一、三个启动入口（U 盘根目录）
  1) 启动-faster.cmd       极速模式：直接在 U 盘里运行，不复制到本地、不启动极域解控。
                           前提：极速模式已准备好（见第三节）。准备一次后永久可用。
  2) 启动-中等.cmd         中等模式：把游戏复制解压到本地盘（D 盘优先）再启动；
                           默认自动复制并启动「极域解控」，适合信息课。
  3) 启动-仪表盘.cmd       控制台（图形界面）：选模式一键启动、改各种开关、
                           启动极域解控、打开目录、清理本地缓存、重新准备极速模式。

二、仪表盘设置（改动即时保存到 OscarMC\config.ini）
  medium_jiyu=1/0     中等模式是否自动复制并启动 极域解控
  medium_restore=1/0  中等模式启动前是否从 U 盘存档备份恢复存档
  medium_sync=1/0     中等模式后台每 30 秒把本地存档备份回 U 盘
  fast_restore=1/0    极速模式启动前是否从 U 盘存档备份恢复（与中等共用存档）
  fast_sync=1/0       极速模式后台每 30 秒把极速存档写回 U 盘备份
  （1=开，0=关；也可以直接用记事本改 OscarMC\config.ini）

三、极速模式（faster，直接读 U 盘）
  - 首次准备：把 payload.zip 解压成 OscarMC\fast\home（约 31948 个文件）。
    本 U 盘已完成。若删除了 fast 目录或换新 U 盘：仪表盘点「重新准备极速模式」，
    或运行 OscarMC\prep_fast.cmd（约 30-45 分钟，中途可断，再次运行会跳过已完成文件续传）。
  - 就绪标志：存在 OscarMC\fast\shard0.ok；完成后仪表盘状态显示「极速模式: 已就绪」。
  - 极速模式直接启动游戏客户端（跳过 horizon-launcher 在 U 盘上复制 138MB 运行目录的步骤），
    实测 U 盘直读约 6-7 秒到主菜单。若 OscarMC\fast\home\run 目录被删，会自动退回启动器
    重新准备一次（约 3.5 分钟），之后又是秒开。
  - 极速模式始终不启动极域解控；存档在 OscarMC\fast\gamehome\saves，
    默认启动前取 U 盘备份、运行中每 30 秒写回备份，和中等模式共用同一套存档。
  - 全新 gamehome 首次启动可能弹一次「Welcome to Minecraft! ... Narrator」提示，
    点 Continue 即可，之后不再出现。

四、中等模式（当前默认，推荐日常用）
  1. 选盘顺序 D -> E -> F -> G（逐盘做写入测试，选第一个可写的）
  2. 首次复制解压约 3 分钟（带进度条）；之后热启动约 18 秒
  3. 步骤：[1/5] 复制解压  [2/5] 启动器  [3/5] 恢复存档  [4/5] 后台存档同步
           [5/5] 复制并启动 极域解控（可在仪表盘关掉）
  4. 存档：本地 X:\OscarMC\gamehome\saves，每 30 秒镜像到 U 盘 saves_backup\saves，
     下次启动自动恢复。

五、目录说明
  启动-faster.cmd / 启动-中等.cmd / 启动-仪表盘.cmd
  OscarMC\config.ini        仪表盘设置
  OscarMC\payload.zip       游戏包（772MB）
  OscarMC\deploy.ps1        中等模式 复制+解压+进度条
  OscarMC\pick.ps1          选可写本地盘
  OscarMC\getcfg.ps1        读取设置
  OscarMC\extract_shard.ps1 极速模式解压（可续传）
  OscarMC\prep_fast.cmd     重新准备极速模式
  OscarMC\dashboard.ps1     仪表盘主程序
  OscarMC\dash.vbs          静默启动仪表盘
  OscarMC\horizon-launcher.exe   Horizon 离线启动器
  OscarMC\极域解控（jiyutainer).exe
  OscarMC\sync_saves.cmd    后台存档同步
  OscarMC\seed\             默认 options.txt / horizon-graphics.txt
  OscarMC\fast\             极速模式数据（home + gamehome）
  saves_backup\saves\       存档备份（中等模式和极速模式共用）

六、注意事项
  - 不需要登录账号、不需要联网、不需要 Java；启动器本身不弹 UAC。
  - 仪表盘的「仅启动 极域解控」会和中等模式一样复制到 D:\A 再运行；
    若解控的驱动需要管理员权限，请右键以管理员身份运行一次。
  - 本机 D:\OscarMC 与 D:\A 已授权普通用户可写；请不要删除这两个文件夹，
    删了普通权限无法在 D 盘根目录重建，中等模式会自动退回 F 盘。
  - 换到别的电脑：中等模式会自动选可写盘（F 等）；极速模式只要 fast\ 已就绪
    就能直接跑，无需权限。游戏运行中请勿拔 U 盘。
