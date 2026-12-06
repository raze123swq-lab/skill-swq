# skill-swq：两台 Windows 共用自定义 Skills

私有仓库：https://github.com/raze123swq-lab/skill-swq
（原仓库名 skills-swq 已改名，旧地址自动跳转到新地址）

当前版本：**0.5.0**（2026-12-06），更新记录见 [CHANGELOG.md](CHANGELOG.md)。

收录 12 个顶层技能，涵盖 CAD、仿真、工程研发、视频和内容制作。
不包含系统技能、插件缓存、密钥、Python 虚拟环境、FFmpeg 安装文件。

## 仓库内容

| 技能 | 体积 | 文件数 | 用途 |
| --- | --- | --- | --- |
| capsule-cinema | 22M | 400 | 本地 AI 短视频工厂：分镜、场景生成、配音、字幕、BGM、组装、QA |
| motion-showreel | — | — | 代码生成动态图形视频 |
| web-video-presentation | — | — | 点击驱动的网页演示 |
| web-design-engineer | — | — | 网页与前端视觉设计 |
| gpt-image-2 | — | — | 图像生成和编辑工作流 |
| beautiful-article | — | — | 把素材制作成网页文章 |
| kb-retriever | — | — | 本地知识库检索 |
| engineering-rnd-orchestrator | — | — | 跨专业研发编排、验证和审核 |
| abaqus-job-recovery | — | — | Abaqus 作业恢复与防重复提交 |
| solidworks-automation | 12M | 430 | SolidWorks 自动化主技能：零件、孔槽、装配、工程图、导出、交付复核 |
| developing-solidworks | 17K | 3 | SolidWorks C# / COM interop 开发（写、改、调试 SolidWorks SDK 代码） |
| solidworks-cad | 40K | 3 | 泵叶轮等机械零件的参数化设计 |

`solidworks-automation/subskills/` 下还有 5 个子技能（各含 SKILL.md、scripts、references）：

- `autocad-automation`：AutoCAD 二维绘图、DWG/DXF/PDF 导出、批量改图
- `solidworks-engineering-drawing`：GB/T 第一角零件图/装配图、尺寸链、孔表、BOM
- `solidworks-fillet-chamfer-cnc`：多圆角/倒角、CNC 友好口袋、有界降级
- `solidworks-threaded-holes`：M3-M12 公制内螺纹孔、攻丝底孔、孔口倒角
- `solidworks-vibecad`：自然语言需求转结构化参数化设计计划

仓库根目录另有三个脚本/文档：`Install-Skills.ps1`（PowerShell 安装）、
`sync-skill-swq.sh`（WorkBuddy 同步）、`CHANGELOG.md`（版本记录）。

三套安装目录的分工：

| 目录 | 用途 | 安装方式 |
| --- | --- | --- |
| `~/.codex/skills` | Codex 使用表中除 solidworks-* 和 engineering-rnd-orchestrator 以外的技能 | `Install-Skills.ps1` |
| `~/.agents/skills` | 存放 solidworks-* 与 engineering-rnd-orchestrator | `Install-Skills.ps1` |
| `~/.workbuddy/skills` | WorkBuddy 使用全部技能 | `sync-skill-swq.sh` |

## 另一台电脑首次安装

在 PowerShell 中运行（需要已安装 Git，并有该私有仓库访问权限）：

```powershell
git clone https://github.com/raze123swq-lab/skill-swq.git "$env:USERPROFILE\Documents\skill-swq"
Set-Location "$env:USERPROFILE\Documents\skill-swq"
powershell -NoProfile -ExecutionPolicy Bypass -File .\Install-Skills.ps1
```

默认保留已有同名技能并报告跳过，不动其他技能。
安装位置见上表。已有克隆只补装缺少的技能时，先执行 git pull --ff-only，再运行安装脚本。
安装后重新打开 Codex 聊天；若未出现技能，重启 Codex Desktop。

## 同步到 WorkBuddy

WorkBuddy 的技能目录是 `~/.workbuddy/skills`，用 bash 脚本安装（Git Bash 或同类环境）：

```bash
git clone https://github.com/raze123swq-lab/skill-swq.git "$HOME/Documents/skill-swq"
cd "$HOME/Documents/skill-swq"
./sync-skill-swq.sh --no-pull --with-subskills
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
./sync-skill-swq.sh -u --with-subskills
```

-UpdateExisting 会先将同名旧技能移到 ~/skill-backups/<唯一编号>/，再复制新版本。
如果两台电脑上同名技能不同，请先合并需要保留的修改，再使用此选项。
备份目录可用于恢复；不会自动删除。

## 发布修改

以仓库 skills/ 下的文件为共同源，在这里编辑。若已修改安装目录中的技能，先把需要共享的修改复制回仓库并审阅差异。

```powershell
git pull --ff-only
git diff
git add skills Install-Skills.ps1 sync-skill-swq.sh CHANGELOG.md README.md
git commit -m "Update shared skills"
git push
```

发布新版本时同步更新 [CHANGELOG.md](CHANGELOG.md)（版本号、日期、新增/变更/说明），
提交后打 tag：

```bash
git tag -a v0.3.0 -m "0.3.0: 仓库改名为 skill-swq，脚本与文档同步更新"
git push origin v0.3.0
```

遇到冲突或远端更新导致拒绝推送时先合并，勿使用强制推送。
新增技能也可使用 `Sync-NewSkills.ps1` 从本机 `~/.codex/skills` 和 `~/.agents/skills` 复制到仓库并提交；加上 `-Push` 会尝试推送。本机已配置每周五 21:00 的计划任务，运行时需要 GitHub 网络和有效的 Git 凭据。

## 本机依赖

同步技能不会安装 SolidWorks、AutoCAD、Python、FFmpeg 或配置 MCP 服务和账号密钥。
CAD 功能仍需另一台电脑具备相应软件及技能文档指定的 Python 依赖。
视频制作需要按 capsule-cinema/runtime/lib/requirements.txt 配置 Python 依赖，并自行安装 FFmpeg/ffprobe。
这些依赖和密钥按每台电脑分别配置。
