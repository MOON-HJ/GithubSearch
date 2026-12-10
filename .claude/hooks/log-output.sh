#!/usr/bin/env bash
# Stop: 턴 마지막 에이전트 응답을 ai/audit.md에 AGENT_OUTPUT으로 추가한다. 실패해도 응답을 막지 않는다.
DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
INPUT=$(cat)
{
  OUTPUT=$(printf '%s' "$INPUT" | /usr/bin/python3 -c '
import json, sys
data = json.load(sys.stdin)
if data.get("stop_hook_active"):
    sys.exit(0)
msg = data.get("last_assistant_message") or ""
if not msg and data.get("transcript_path"):
    last = ""
    with open(data["transcript_path"]) as f:
        for line in f:
            try:
                entry = json.loads(line)
            except ValueError:
                continue
            role = entry.get("type")
            content = (entry.get("message") or {}).get("content")
            if role == "user" and isinstance(content, str):
                last = ""
            elif role == "assistant" and isinstance(content, list):
                texts = [c.get("text", "") for c in content if c.get("type") == "text"]
                if any(t.strip() for t in texts):
                    last = "\n".join(texts)
    msg = last
print(msg, end="")
') || exit 0
  [ -n "$(printf '%s' "$OUTPUT" | tr -d '[:space:]')" ] || exit 0
  MASKED=$(printf '%s' "$OUTPUT" | /usr/bin/python3 "$DIR/.claude/hooks/mask.py") || exit 0
  ISSUE=$(head -n1 "$DIR/ai/current-work" 2>/dev/null | tr -d '[:space:]')
  [ -n "$ISSUE" ] && ISSUE="#$ISSUE" || ISSUE="unassigned"
  LOG="$DIR/ai/audit.md"
  mkdir -p "$DIR/ai"
  [ -f "$LOG" ] || printf '# Audit Log\n\n' >"$LOG"
  printf '## Agent Output\n**Timestamp**: %s\n**Issue**: %s\n**Event**: AGENT_OUTPUT\n**Agent Output**:\n\n%s\n\n---\n\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ISSUE" "$MASKED" >>"$LOG"
} 2>/dev/null
exit 0
