# GTA 6 存档云备份

把《GTA 6》(Larp / Americas Launcher 一键启动，CNF-Larp-Community) 的存档同步到这个**私人仓库**。

## 存档来源

```
%LOCALAPPDATA%\CNF-Larp-Community\data\7952987A\saves
```

## 用法

- 双击 `sync-saves.cmd`：检测到游戏没在跑就同步一次，然后提交并推送到本仓库。
- 游戏运行中会跳过（避免复制到写了一半的存档）。确实要强推时用：

```powershell
powershell -ExecutionPolicy Bypass -File .\sync-saves.ps1 -Force
```

- 已安装计划任务 **GTA6 Save Sync**，每 30 分钟检查一次，游戏没在跑才同步。

## 恢复存档

1. 先退出游戏。
2. 把本仓库 `saves\` 里的内容复制回上面的来源目录（整个替换）。

## 说明

- 每 30 分钟的判断依据是 `larp.exe` / `game_scarlett_master.exe` 是否在运行。
- `SAVES.md` 每次同步会自动生成，列出当前槽位和保存时间。
- 仓库只存存档，不含游戏本体。
