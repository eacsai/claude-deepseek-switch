# Claude Code 后端切换脚本
# 用法：
#   source ~/claude-switch.sh        # 加载函数到当前 shell
#   use_deepseek [pro|flash]         # 切到 DeepSeek（默认 pro）
#   use_claude                       # 切回 Claude 官方（硬清所有相关变量）
#   claude_status                    # 查看当前后端
#
# 首次使用前：
#   echo 'sk-xxxxxxxx' > ~/.deepseek_api_key
#   chmod 600 ~/.deepseek_api_key

_DEEPSEEK_KEY_FILE="$HOME/.deepseek_api_key"
_DEEPSEEK_BASE_URL="https://api.deepseek.com/anthropic"

use_deepseek() {
    local variant="${1:-pro}"
    local model
    case "$variant" in
        pro)   model="deepseek-v4-pro" ;;
        flash) model="deepseek-v4-flash" ;;
        *)
            echo "用法: use_deepseek [pro|flash]" >&2
            return 1
            ;;
    esac

    if [ ! -f "$_DEEPSEEK_KEY_FILE" ]; then
        echo "错误: 找不到 $_DEEPSEEK_KEY_FILE" >&2
        echo "请先运行: echo 'sk-xxxx' > $_DEEPSEEK_KEY_FILE && chmod 600 $_DEEPSEEK_KEY_FILE" >&2
        return 1
    fi

    local perms
    perms=$(stat -c '%a' "$_DEEPSEEK_KEY_FILE" 2>/dev/null)
    if [ -n "$perms" ] && [ "$perms" != "600" ] && [ "$perms" != "400" ]; then
        echo "警告: $_DEEPSEEK_KEY_FILE 权限为 $perms，建议 chmod 600" >&2
    fi

    local key
    key=$(tr -d '[:space:]' < "$_DEEPSEEK_KEY_FILE")
    if [ -z "$key" ]; then
        echo "错误: $_DEEPSEEK_KEY_FILE 内容为空" >&2
        return 1
    fi

    export ANTHROPIC_BASE_URL="$_DEEPSEEK_BASE_URL"
    export ANTHROPIC_AUTH_TOKEN="$key"
    unset ANTHROPIC_API_KEY  # 避免与 AUTH_TOKEN 冲突
    export ANTHROPIC_MODEL="$model"
    export ANTHROPIC_DEFAULT_OPUS_MODEL="$model"
    export ANTHROPIC_DEFAULT_SONNET_MODEL="$model"
    export ANTHROPIC_DEFAULT_HAIKU_MODEL="deepseek-v4-flash"
    export ANTHROPIC_SMALL_FAST_MODEL="deepseek-v4-flash"
    export CLAUDE_CODE_SUBAGENT_MODEL="deepseek-v4-flash"
    export CLAUDE_CODE_EFFORT_LEVEL="max"

    echo "已切换到 DeepSeek ($model)"
    echo "重启 claude 命令后生效"
}

use_claude() {
    # 硬清：强制 unset 所有相关变量，无视任何状态
    unset ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_API_KEY \
          ANTHROPIC_MODEL ANTHROPIC_SMALL_FAST_MODEL \
          ANTHROPIC_DEFAULT_OPUS_MODEL ANTHROPIC_DEFAULT_SONNET_MODEL \
          ANTHROPIC_DEFAULT_HAIKU_MODEL \
          CLAUDE_CODE_SUBAGENT_MODEL CLAUDE_CODE_EFFORT_LEVEL
    echo "已切回 Claude 官方（所有相关变量已清空）"
    echo "重启 claude 命令后生效"
}

# claude_reset 是 use_claude 的别名，保留向后兼容
claude_reset() {
    use_claude
}

claude_status() {
    echo "ANTHROPIC_BASE_URL = ${ANTHROPIC_BASE_URL:-(未设置，使用 Claude 官方)}"
    echo "ANTHROPIC_MODEL    = ${ANTHROPIC_MODEL:-(未设置)}"
    echo "ANTHROPIC_SMALL_FAST_MODEL = ${ANTHROPIC_SMALL_FAST_MODEL:-(未设置)}"
    if [ -n "${ANTHROPIC_AUTH_TOKEN:-}" ]; then
        echo "ANTHROPIC_AUTH_TOKEN = ***已设置 (长度 ${#ANTHROPIC_AUTH_TOKEN})***"
    elif [ -n "${ANTHROPIC_API_KEY:-}" ]; then
        echo "ANTHROPIC_API_KEY = ***已设置 (长度 ${#ANTHROPIC_API_KEY})***"
    else
        echo "ANTHROPIC_AUTH_TOKEN/API_KEY = (未设置)"
    fi
}
