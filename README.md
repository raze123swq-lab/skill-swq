# skills-swq：两台 Windows 共用自定义 Skills

私有仓库：https://github.com/raze123swq-lab/skills-swq

当前版本：**0.2.0**（2026-10-18），更新记录见 [CHANGELOG.md](CHANGELOG.md)。

包含 capsule-cinema、solidworks-automation（含子技能）、solidworks-cad、developing-solidworks。
不包含系统技能、插件缓存、密钥、Python 虚拟环境、FFmpeg 安装文件。

三套安装目录的分工：

| 目录 | 用途 | 安装方式 |
| --- | --- | --- |
| `~/.codex/skills` | Codex 使用 capsule-cinema、developing-solidworks | `Install-Skills.ps1` |
| `~/.agents/skills` | OpenClaw/Agent 使用 solidworks-* | `Install-Skills.ps1` |
| `~/.workbuddy/skills` | WorkBuddy 使用全部技能 | `sync-skills-swq.sh` |

## 另一台电脑首次安装

在 PowerShell 中运行（需要已安装 Git，并有该私有仓库访问权限）：

```powershell
git clone https://github.com/raze123swq-lab/skills-swq.git "$env:USERPROFILE\Documents\skills-swq"
Set-Location "$env:USERPROFILE\Documents\skills-swq"
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install-Skills.ps1
```

默认保留已有同名技能并报告跳过，不动其他技能。
capsule-cinema 安装到 ~/.codex/skills；solidworks-* 安装到 ~/.agents/skills。
安装后重新打开 Codex 聊天；若未出现技能，重启 Codex Desktop。

## 同步到 WorkBuddy

WorkBuddy 的技能目录是 `~/.workbuddy/skills`，用 bash 脚本安装（Git Bash 或同类环境）：

```bash
git clone https://github.com/raze123swq-lab/skills-swq.git "$HOME/Documents/skills-swq"
cd "$HOME/Documents/skills-swq"
./sync-skills-swq.sh --no-pull --with-subskills
```

常用参数：

- `--with-subskills`：把 `solidworks-automation/subskills/` 下的 5 个子技能也装成顶层技能。
  WorkBuddy 只扫描顶层目录，嵌套的子技能默认只能靠父技能路由；装成顶层后可被直接触发。
- `-u`：更新已有技能，先把旧版移到 `~/skill-backups/<时间戳>/` 再覆盖。
- `--no-pull`：跳过 `git pull`，用本地已有的克隆。

脚本不会复制 `.env` 和 `__pycache__`。安装后需重新加载 WorkBuddy 会话才能识别新技能。

## 接收更新

```powershell
git pull --ff-only
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install-Skills.ps1 -UpdateExisting
```

WorkBuddy 侧：

```bash
./sync-skills-swq.sh -u --with-subskills
```

-UpdateExisting 会先将同名旧技能移到 ~/skill-backups/<唯一编号>/，再复制新版本。
如果两台电脑上同名技能不同，请先合并需要保留的修改，再使用此选项。
备份目录可用于恢复；不会自动删除。

## 发布修改

以仓库 skills/ 下的文件为共同源，在这里编辑。若已修改安装目录中的技能，先把需要共享的修改复制回仓库并审阅差异。

```powershell
git pull --ff-only
git diff
git add skills Install-Skills.ps1 sync-skills-swq.sh CHANGELOG.md README.md
git commit -m "Update shared skills"
git push
```

发布新版本时同步更新 [CHANGELOG.md](CHANGELOG.md)（版本号、日期、新增/变更/说明），
提交后打 tag：

```bash
git tag -a v0.2.0 -m "0.2.0: WorkBuddy 同步脚本 + developing-solidworks"
git push origin v0.2.0
```

遇到冲突或远端更新导致拒绝推送时先合并，勿使用强制推送。
这套流程需要手动 pull/push，不是后台自动同步。

## 本机依赖

同步技能不会安装 SolidWorks、AutoCAD、Python、FFmpeg 或配置 MCP 服务和账号密钥。
CAD 功能仍需另一台电脑具备相应软件及技能文档指定的 Python 依赖。
视频制作需要按 capsule-cinema/runtime/lib/requirements.txt 配置 Python 依赖，并自行安装 FFmpeg/ffprobe。
这些依赖和密钥按每台电脑分别配置。
