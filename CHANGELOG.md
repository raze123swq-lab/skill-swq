# 更新日志

本项目使用语义化版本（MAJOR.MINOR.PATCH）：

- MAJOR：破坏性变更，例如安装目录或同步流程不兼容的改动
- MINOR：新增技能、新增安装/同步能力，向下兼容
- PATCH：文档修正、脚本小修，不改变技能内容和用法

版本号同时打 Git tag（`v0.2.0` 这样），便于另一台电脑回退到某个版本。

## [0.5.0] - 2026-12-06

- 新增 engineering-rnd-orchestrator，并在 Windows 上安装到 ~/.agents/skills。
- 同步 solidworks-automation 技能说明，更新安装文档。

## [0.4.0] - 2026-11-06

### 新增

- 收录 Garden Skills 的 6 个技能：`motion-showreel`、`web-video-presentation`、`web-design-engineer`、`gpt-image-2`、`beautiful-article`、`kb-retriever`。
- 收录 `abaqus-job-recovery`。
- 新增 `Sync-NewSkills.ps1`，用于发现本机新增技能、复制到仓库并提交；可选 `-Push` 推送。本机配置每周五 21:00 运行的计划任务。

### 说明

- 自动同步依赖运行时 GitHub 网络和有效 Git 凭据；本机计划任务尚未完成一次成功运行的验证。

## [0.3.0] - 2026-10-18

### 变更

- 仓库改名：`raze123swq-lab/skills-swq` → `raze123swq-lab/skill-swq`（GitHub 侧重命名，
  旧地址自动跳转）。本地 clone 目录名、`origin` remote URL、README 中的 clone 命令同步更新。
- 同步脚本改名：`sync-skills-swq.sh` → `sync-skill-swq.sh`（含执行位，`100755`），
  脚本内注释与 README 引用同步更新。
- README 新增「仓库内容」章节：4 个技能与 5 个子技能的体积、文件数、用途一览，
  便于另一台电脑在 clone 前判断要不要拉全量。

### 未改动

- 4 个技能与 5 个子技能的内容均未改动，本次只涉及仓库名、脚本名与文档。
- `Install-Skills.ps1` 未改动，仍安装到 `~/.codex/skills` 与 `~/.agents/skills`。

## [0.2.0] - 2026-10-18

### 新增

- `sync-skill-swq.sh`：面向 WorkBuddy 的 bash 同步脚本，把 `skills/` 下的技能安装到
  `~/.workbuddy/skills/`。支持 `--no-pull`（跳过 git pull）、`-u`（更新前把旧版备份到
  `~/skill-backups/<时间戳>/`）、`--with-subskills`（子技能另装成顶层，便于直接触发）。
  复制时会剔除 `.env` 与 `__pycache__`，不会搬运密钥和生成产物。
- `skills/developing-solidworks/`：SolidWorks C# / COM interop 开发技能，17 KB。
  之前只存在于其中一台电脑的 `~/.codex/skills/`，未纳入仓库，另一台电脑同步不到。

### 变更

- README 增加「同步到 WorkBuddy」章节，说明三套安装目录（`~/.codex/skills`、
  `~/.agents/skills`、`~/.workbuddy/skills`）的分工与更新命令。
- 明确仓库只放技能本体：密钥、Python 依赖、FFmpeg、CAD 软件仍按每台电脑分别配置。

### 说明

- 本次没有改动任何已有技能的内容，`capsule-cinema`、`solidworks-automation`
  （含 5 个子技能）、`solidworks-cad` 与 0.1.0 完全一致。
- WorkBuddy 只扫描技能根目录下的顶层目录，`solidworks-automation/subskills/` 里的子技能
  不会被自动发现。默认由父技能路由；如需独立触发，用 `--with-subskills` 装成顶层。

## [0.1.0] - 2026-10-14

### 新增

- 初始共享技能集：`capsule-cinema`、`solidworks-automation`（含 5 个子技能）、`solidworks-cad`。
- `Install-Skills.ps1`：Windows 安装脚本。`capsule-cinema` 装到 `~/.codex/skills`，
  `solidworks-*` 装到 `~/.agents/skills`；默认跳过同名已有技能，`-UpdateExisting`
  先备份再覆盖。
- README：两台 Windows 电脑之间的 clone / pull / push 手动同步流程。
