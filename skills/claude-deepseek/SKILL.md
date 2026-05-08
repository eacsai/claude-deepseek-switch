---
name: claude-deepseek
description: Configure Claude Code to use DeepSeek (V4 Pro / Flash) as its backend model. Walks the user through saving the DeepSeek API key, sourcing the switch script, and verifying the setup. Use when the user wants to swap Claude Code's backend to DeepSeek or verify an existing DeepSeek setup.
---

# Switch Claude Code to DeepSeek

When this skill is invoked, your job is to get the user's Claude Code session running on DeepSeek's Anthropic-compatible API. The shell-side wiring (functions `use_deepseek` / `use_claude` / `claude_status`) lives in `~/claude-switch.sh`, which the install step has already placed and registered in `~/.bashrc`.

## Steps

1. **Verify install**
   - Check that `~/claude-switch.sh` exists. If missing, tell the user to run the installer:
     ```bash
     curl -fsSL https://raw.githubusercontent.com/eacsai/claude-deepseek-switch/main/install.sh | bash
     ```
   - Check that `~/.bashrc` contains `source ~/claude-switch.sh`. If not, append it.

2. **Make sure the API key file exists**
   - Path: `~/.deepseek_api_key`
   - If missing or empty, ask the user for their DeepSeek API key (from https://platform.deepseek.com/api_keys). Save it with `echo '<key>' > ~/.deepseek_api_key && chmod 600 ~/.deepseek_api_key`.
   - If the file exists but permissions aren't `600`/`400`, fix with `chmod 600`.

3. **Verify the key works** (optional but recommended)
   - Run a single auth check:
     ```bash
     KEY=$(tr -d '[:space:]' < ~/.deepseek_api_key)
     curl -sS --max-time 15 \
       -H "Authorization: Bearer $KEY" \
       -H "anthropic-version: 2023-06-01" \
       -H "content-type: application/json" \
       -w "\n[HTTP %{http_code}]\n" \
       https://api.deepseek.com/anthropic/v1/messages \
       -d '{"model":"deepseek-v4-pro","max_tokens":20,"messages":[{"role":"user","content":"hi"}]}'
     ```
   - HTTP 200 = key valid. HTTP 401 = key invalid or no balance — direct user back to DeepSeek dashboard.

4. **Tell the user how to activate**
   - In any terminal where they want to launch Claude Code on DeepSeek:
     ```bash
     source ~/.bashrc        # only needed once per terminal
     use_deepseek            # default → deepseek-v4-pro
     # or: use_deepseek flash → deepseek-v4-flash
     claude                  # restart claude code so env vars take effect
     ```
   - Important: env vars are **per-shell**. If the user runs `use_deepseek` in terminal A, then opens `claude` in terminal B, B won't see the change. They must run `use_deepseek` and `claude` in the same terminal.

5. **Switching back**
   - `use_claude` — clears all `ANTHROPIC_*` / `CLAUDE_CODE_*` vars set by `use_deepseek`. Restart claude after.
   - If after `use_claude` Claude Code still shows DeepSeek as the active model, run `/model` inside Claude Code to override the persisted model selection.

6. **Diagnosing "claude code 一直转圈连接不上"**
   - Most common cause: invalid API key — DeepSeek server returns 401 and Claude Code retries silently. Run the curl check from step 3.
   - Second cause: env vars not actually set (different terminal). Run `claude_status` to inspect; expect `ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic` and `ANTHROPIC_AUTH_TOKEN` to be set.
   - Third cause: outbound proxy interfering — try `unset http_proxy https_proxy all_proxy` then retry curl.

## Notes

- The script supports two model variants via `use_deepseek pro` (default) and `use_deepseek flash`.
- All env vars set by `use_deepseek` follow DeepSeek's official Claude Code integration guide (https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code), including `ANTHROPIC_DEFAULT_OPUS_MODEL` / `SONNET_MODEL` / `HAIKU_MODEL`, `CLAUDE_CODE_SUBAGENT_MODEL=deepseek-v4-flash`, and `CLAUDE_CODE_EFFORT_LEVEL=max`.
- Do not commit `~/.deepseek_api_key` to any repo; the installer never touches it.
