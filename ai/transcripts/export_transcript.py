#!/usr/bin/env python3
"""Claude Code 세션 기록(JSONL)을 가림 처리한 Markdown으로 내보낸다.

사용: export_transcript.py <출력 폴더> <세션.jsonl>...
실제 이름·이메일 등 가릴 값은 저장소에 두지 않고 TRANSCRIPT_MASK_FILE(기본 ai/.transcript-mask.json)의
{"원문": "대체"} 표에서 읽는다.
"""
import json
import os
import re
import sys
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".claude", "hooks"))
from mask import mask  # noqa: E402

KST = timezone(timedelta(hours=9))
DEFAULT_LIMIT_BYTES = 450_000
SKIPPED_PREFIXES = ("<task-notification", "<agent-message", "Another Claude session sent a message", "<command-")
SYSTEM_BLOCK = re.compile(r"<system-reminder>.*?</system-reminder>", re.S)
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
UDID = re.compile(r"(?<![0-9A-Fa-f])[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}(?![0-9A-Fa-f])")
TOOL_SUMMARY_KEYS = ("description", "file_path", "pattern", "query", "url", "prompt", "skill", "action")


@dataclass
class Turn:
    speaker: str
    timestamp: str
    text: str


def to_turns(records):
    turns = []
    for record in records:
        if record.get("isSidechain") or record.get("isMeta") or record.get("isCompactSummary"):
            continue
        kind = record.get("type")
        content = (record.get("message") or {}).get("content")
        timestamp = record.get("timestamp", "")
        if kind == "user":
            text = _user_text(content)
            if text:
                turns.append(Turn("사람", timestamp, text))
        elif kind == "assistant" and isinstance(content, list):
            for block in content:
                text = _assistant_text(block)
                if text:
                    turns.append(Turn("AI", timestamp, text))
    return turns


def _user_text(content):
    if isinstance(content, str):
        parts = [content]
    elif isinstance(content, list):
        if any(block.get("type") == "tool_result" for block in content):
            return ""
        parts = [block.get("text", "") if block.get("type") == "text" else "[이미지]" for block in content if block.get("type") in ("text", "image")]
    else:
        return ""
    text = SYSTEM_BLOCK.sub("", "\n".join(parts)).strip()
    return "" if text.startswith(SKIPPED_PREFIXES) else text


def _assistant_text(block):
    if block.get("type") == "text":
        return block.get("text", "").strip()
    if block.get("type") == "tool_use":
        tool_input = block.get("input") or {}
        summary = next((str(tool_input[key]) for key in TOOL_SUMMARY_KEYS if tool_input.get(key)), "")
        if not summary and tool_input.get("command"):
            summary = str(tool_input["command"])
        summary = summary.strip().splitlines()[0][:160] if summary.strip() else ""
        return f"도구 `{block.get('name')}`: {summary}" if summary else f"도구 `{block.get('name')}`"
    return ""


def mask_text(text, table):
    text = mask(text)
    text = EMAIL.sub("<email>", text)
    text = UDID.sub("<udid>", text)
    for original, replacement in sorted(table.items(), key=lambda item: -len(item[0])):
        text = text.replace(original, replacement)
    return text


def render_turn(turn):
    when = datetime.fromisoformat(turn.timestamp.replace("Z", "+00:00")).astimezone(KST).strftime("%Y-%m-%d %H:%M KST")
    body = "\n".join(f"> {line}" if line else ">" for line in turn.text.splitlines()) if turn.speaker == "사람" else turn.text
    return f"### {turn.speaker} · {when}\n\n{body}\n\n"


def write_transcript(turns, out_dir, limit_bytes, mask_table):
    os.makedirs(out_dir, exist_ok=True)
    parts = []
    current, size = [], 0
    for turn in turns:
        chunk = render_turn(Turn(turn.speaker, turn.timestamp, mask_text(turn.text, mask_table)))
        chunk_size = len(chunk.encode())
        if current and size + chunk_size > limit_bytes:
            parts.append(current)
            current, size = [], 0
        current.append((turn, chunk))
        size += chunk_size
    if current:
        parts.append(current)

    index = ["# 대화 기록", "", "Claude Code 세션 기록을 가림 처리해 내보낸 것. 사람 입력, AI 답변, 도구 호출 요약만 담고 도구 출력·내부 추론은 뺐다.", "", "| # | 파일 | 시작 | 끝 | 사람 입력 |", "|---|---|---|---|---|"]
    for number, part in enumerate(parts, start=1):
        name = f"{number:02d}.md"
        with open(os.path.join(out_dir, name), "w") as file:
            file.write("".join(chunk for _, chunk in part))
        first, last = part[0][0], part[-1][0]
        prompts = sum(1 for turn, _ in part if turn.speaker == "사람")
        index.append(f"| {number} | [{name}]({name}) | {_kst(first.timestamp)} | {_kst(last.timestamp)} | {prompts} |")
    with open(os.path.join(out_dir, "README.md"), "w") as file:
        file.write("\n".join(index) + "\n")


def _kst(timestamp):
    return datetime.fromisoformat(timestamp.replace("Z", "+00:00")).astimezone(KST).strftime("%m-%d %H:%M")


def main(argv):
    if len(argv) < 3:
        sys.stderr.write(__doc__)
        return 2
    out_dir, paths = argv[1], argv[2:]
    table_path = os.environ.get("TRANSCRIPT_MASK_FILE", os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".transcript-mask.json"))
    table = {}
    if os.path.exists(table_path):
        with open(table_path) as file:
            table = json.load(file)
    records = []
    for path in paths:
        with open(path) as file:
            records.extend(json.loads(line) for line in file if line.strip())
    write_transcript(to_turns(records), out_dir, DEFAULT_LIMIT_BYTES, table)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
