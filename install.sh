#!/usr/bin/env bash
# 一键安装：把 claude-switch.sh 放到 ~/，并在 .bashrc 里 source 它
# 同时安装 Claude Code skill 到 ~/.claude/skills/claude-deepseek/
#
# 使用：
#   curl -fsSL https://raw.githubusercontent.com/eacsai/claude-deepseek-switch/main/install.sh | bash
# 或本地：
#   bash install.sh

set -e

REPO_RAW="https://raw.githubusercontent.com/eacsai/claude-deepseek-switch/main"
SCRIPT_DST="$HOME/claude-switch.sh"
BASHRC="$HOME/.bashrc"
SOURCE_LINE='[ -f ~/claude-switch.sh ] && source ~/claude-switch.sh'
SKILL_DIR="$HOME/.claude/skills/claude-deepseek"

# 判断是远程安装还是本地（脚本所在目录有同名文件即视为本地）
SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"

echo ">>> 安装 claude-switch.sh 到 $SCRIPT_DST"
if [ -n "$SELF_DIR" ] && [ -f "$SELF_DIR/claude-switch.sh" ]; then
    cp "$SELF_DIR/claude-switch.sh" "$SCRIPT_DST"
else
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$REPO_RAW/claude-switch.sh" -o "$SCRIPT_DST"
    elif command -v wget >/dev/null 2>&1; then
        wget -q "$REPO_RAW/claude-switch.sh" -O "$SCRIPT_DST"
    else
        echo "错误: 系统缺少 curl 和 wget" >&2
        exit 1
    fi
fi

echo ">>> 注册到 $BASHRC"
if [ -f "$BASHRC" ] && grep -Fq "$SOURCE_LINE" "$BASHRC"; then
    echo "    已存在，跳过"
else
    {
        echo ""
        echo "# Claude Code 后端切换（DeepSeek / Claude 官方）"
        echo "$SOURCE_LINE"
    } >> "$BASHRC"
    echo "    已追加"
fi

echo ">>> 安装 Claude Code skill 到 $SKILL_DIR"
mkdir -p "$SKILL_DIR"
if [ -n "$SELF_DIR" ] && [ -f "$SELF_DIR/skills/claude-deepseek/SKILL.md" ]; then
    cp "$SELF_DIR/skills/claude-deepseek/SKILL.md" "$SKILL_DIR/SKILL.md"
else
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$REPO_RAW/skills/claude-deepseek/SKILL.md" -o "$SKILL_DIR/SKILL.md"
    else
        wget -q "$REPO_RAW/skills/claude-deepseek/SKILL.md" -O "$SKILL_DIR/SKILL.md"
    fi
fi

cat <<'EOF'

>>> 安装完成

下一步：
  1. 把你的 DeepSeek API Key 写入文件：
       echo 'sk-xxxxxxxx' > ~/.deepseek_api_key
       chmod 600 ~/.deepseek_api_key
     (从 https://platform.deepseek.com/api_keys 获取)

  2. 让脚本在当前 shell 生效：
       source ~/.bashrc

  3. 切到 DeepSeek 并启动 claude code：
       use_deepseek
       claude

  其他命令：
       use_claude         # 切回 Claude 官方
       claude_status      # 查看当前后端

  在 Claude Code 内还可以用 skill：/claude-deepseek
EOF
