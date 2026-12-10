#!/usr/bin/env bash
# UserPromptSubmit: 사람 입력을 ai/audit.md에 HUMAN_INPUT으로 추가한다. 실패해도 프롬프트를 막지 않는다.
DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
INPUT=$(cat)
{
  PROMPT=$(printf '%s' "$INPUT" | /usr/bin/python3 -c 'import json,sys; print(json.load(sys.stdin).get("prompt",""), end="")') || exit 0
  FIRST=$(printf '%s\n' "$PROMPT" | sed -n '/[^[:space:]]/{s/^[[:space:]]*//;p;q;}')
  case "$FIRST" in
    "<task-notification"*|"<system-reminder"*|"<agent-message"*|"") exit 0 ;;
  esac
  MASKED=$(printf '%s' "$PROMPT" | /usr/bin/python3 "$DIR/.claude/hooks/mask.py") || exit 0
  ISSUE=$(head -n1 "$DIR/ai/current-work" 2>/dev/null | tr -d '[:space:]')
  [ -n "$ISSUE" ] && ISSUE="#$ISSUE" || ISSUE="unassigned"
  LOG="$DIR/ai/audit.md"
  mkdir -p "$DIR/ai"
  [ -f "$LOG" ] || printf '# Audit Log\n\n' >"$LOG"
  printf '## Human Input\n**Timestamp**: %s\n**Issue**: %s\n**Event**: HUMAN_INPUT\n**User Input**:\n\n%s\n\n---\n\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ISSUE" "$MASKED" >>"$LOG"
} 2>/dev/null
exit 0
