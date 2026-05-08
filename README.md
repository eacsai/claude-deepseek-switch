# claude-deepseek-switch

把 Claude Code 的后端一键切到 DeepSeek（V4 Pro / Flash），随时切回 Claude 官方。
跨服务器复用：一行 `curl` 装好所有东西，再补一个 API key 就能用。

## 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/eacsai/claude-deepseek-switch/main/install.sh | bash
```

安装做的事：

- 把 `claude-switch.sh` 放到 `~/`
- 在 `~/.bashrc` 里追加 `source ~/claude-switch.sh`（每次开终端自动加载）
- 安装 Claude Code skill 到 `~/.claude/skills/claude-deepseek/`，方便在 claude 里用 `/claude-deepseek` 引导式配置

## 让 Claude Code 帮你装

如果你机器上已经装了 Claude Code，可以直接让 claude 跑完整个流程（包括引导你保存 API key、测试连接）。

**方式 A — 在已运行的 claude 会话里粘贴：**

```
请帮我安装 https://github.com/eacsai/claude-deepseek-switch ：先跑它的 install.sh，然后引导我保存 DeepSeek API key 并测试连接。
```

**方式 B — 命令行一行调起 claude：**

```bash
claude -p "请帮我安装 https://github.com/eacsai/claude-deepseek-switch ：先跑 install.sh，再引导我保存 DeepSeek API key 并测试连接"
```

## 配置 API Key

去 https://platform.deepseek.com/api_keys 生成 key，然后：

```bash
echo 'sk-xxxxxxxx' > ~/.deepseek_api_key
chmod 600 ~/.deepseek_api_key
```

## 使用

```bash
source ~/.bashrc       # 让函数在当前 shell 生效（仅当前终端，新开自动加载）

use_deepseek           # 切到 DeepSeek V4 Pro
use_deepseek flash     # 切到 DeepSeek V4 Flash
use_claude             # 切回 Claude 官方（硬清所有相关变量）
claude_status          # 查看当前后端

claude                 # 启动 claude code
```

> 切换后必须**重启 claude code 进程**才会生效。

## 设计要点

- API key 单独存文件 `~/.deepseek_api_key`（chmod 600），不写进 shell 配置或脚本，避免泄漏
- `use_claude` 是硬清：直接 unset 所有 `ANTHROPIC_*` / `CLAUDE_CODE_*`，避免半残留状态
- 环境变量是 per-shell 的：在哪个终端 `use_deepseek`，就要在哪个终端跑 `claude`
- 完整对齐 DeepSeek 官方 [Claude Code 接入文档](https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code) 的所有环境变量

## 文件结构

```
.
├── README.md
├── install.sh                                # 一键安装
├── claude-switch.sh                          # 核心 shell 函数
└── skills/
    └── claude-deepseek/
        └── SKILL.md                          # Claude Code skill
```

## 常见问题

**问：用了 `use_deepseek` 后 claude code 一直转圈连不上？**
基本上是 API key 无效（DeepSeek 余额为 0 也会被当无效）。手动测一下：
```bash
KEY=$(tr -d '[:space:]' < ~/.deepseek_api_key)
curl -sS -H "Authorization: Bearer $KEY" -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  https://api.deepseek.com/anthropic/v1/messages \
  -d '{"model":"deepseek-v4-pro","max_tokens":20,"messages":[{"role":"user","content":"hi"}]}'
```
返回 200 = 正常；返回 401 = key 无效。

**问：`use_claude` 之后 Claude Code 顶部还显示 deepseek？**
1. 先确认在同一个终端跑 `use_claude` 和 `claude`（环境变量是 per-shell 的）
2. 如果环境变量已清空但模型名仍是 deepseek，进 claude code 后输 `/model` 选 Claude 模型即可

## License

MIT
