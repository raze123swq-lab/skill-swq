#!/usr/bin/env bash
# 把 skills-swq 仓库里的技能同步到 WorkBuddy 的用户技能目录。
#
#   ./sync-skills-swq.sh              首次安装（已存在同名技能则跳过）
#   ./sync-skills-swq.sh -u           更新：先把旧版备份到 ~/skill-backups/<时间戳>/ 再覆盖
#   ./sync-skills-swq.sh --no-pull    跳过 git pull，用本地已有的克隆
#
# 默认目标：~/.workbuddy/skills
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$SCRIPT_DIR/skills-swq"
TARGET="${TARGET:-$HOME/.workbuddy/skills}"
UPDATE=0
DO_PULL=1
WITH_SUBSKILLS=0

for arg in "$@"; do
  case "$arg" in
    -u|--update) UPDATE=1 ;;
    --no-pull)   DO_PULL=0 ;;
    --with-subskills) WITH_SUBSKILLS=1 ;;   # 子技能也装成顶层技能，便于直接触发
    -h|--help)   sed -n '2,10p' "${BASH_SOURCE[0]}"; exit 0 ;;
    *)           REPO_DIR="$arg" ;;
  esac
done

SRC="$REPO_DIR/skills"
if [[ ! -d "$SRC" ]]; then
  echo "找不到技能源目录：$SRC" >&2
  exit 1
fi

if [[ "$DO_PULL" -eq 1 && -d "$REPO_DIR/.git" ]]; then
  echo "==> git pull --ff-only"
  git -C "$REPO_DIR" pull --ff-only
fi

mkdir -p "$TARGET"

installed=(); updated=(); skipped=()
for src in "$SRC"/*/; do
  name="$(basename "$src")"
  dest="$TARGET/$name"
  replaced=0
  if [[ -d "$dest" ]]; then
    if [[ "$UPDATE" -eq 0 ]]; then
      skipped+=("$name")
      continue
    fi
    backup="$HOME/skill-backups/$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup"
    mv "$dest" "$backup/$name"
    echo "    备份：$backup/$name"
    replaced=1
  fi
  cp -R "$src" "$dest"
  # 不搬运密钥、缓存和生成产物
  rm -f "$dest/runtime/.env"
  find "$dest" -type d -name "__pycache__" -prune -exec rm -rf {} + 2>/dev/null || true
  if [[ "$replaced" -eq 1 ]]; then
    updated+=("$name")
  else
    installed+=("$name")
  fi
done

# 可选：把子技能另装成顶层技能。WorkBuddy 只扫描顶层目录，嵌套的子技能
# 只能靠父技能路由到；装成顶层后可以直接被触发。父技能内的副本保持不动。
if [[ "$WITH_SUBSKILLS" -eq 1 ]]; then
  echo "==> 安装子技能到顶层"
  for src in "$SRC"/*/subskills/*/; do
    [[ -d "$src" ]] || continue
    name="$(basename "$src")"
    dest="$TARGET/$name"
    if [[ -d "$dest" ]]; then
      echo "    = 已存在，跳过：$name"
      continue
    fi
    cp -R "$src" "$dest"
    installed+=("$name(sub)")
  done
fi

echo
echo "新安装：${installed[*]:-（无）}"
echo "已更新：${updated[*]:-（无）}"
echo "跳过（已存在）：${skipped[*]:-（无）}"
echo "目标目录：$TARGET"
echo
echo "WorkBuddy 需要重新加载会话才能识别新技能。"
