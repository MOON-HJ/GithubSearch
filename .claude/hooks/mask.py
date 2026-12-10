#!/usr/bin/env python3
"""표준 입력 텍스트에서 임시 경로·홈 경로·사용자 이름·토큰을 가려 표준 출력으로 낸다."""
import os
import re
import sys


def mask(text: str) -> str:
    text = re.sub(r"(?:/private)?/var/folders/[^\s`'\")]*", "<tmp>", text)
    text = re.sub(r"(?:/private)?/tmp(?:/[^\s`'\")]*)?", "<tmp>", text)
    home = os.environ.get("HOME", "")
    if home and home != "/":
        text = text.replace(home, "~")
    user = os.path.basename(home.rstrip("/")) if home else ""
    if user:
        text = text.replace(f"-Users-{user.replace('.', '-')}-", "-Users-<user>-")
    text = re.sub(r"/Users/[^/\s`'\")]+", "/Users/<user>", text)
    text = re.sub(r"-Users-[^-\s/]+(?:\.[^-\s/]+)*-", "-Users-<user>-", text)
    text = re.sub(
        r"(?<![A-Za-z0-9_-])(?:ghp_|gho_|ghu_|ghs_|ghr_|github_pat_|sk-)[A-Za-z0-9_-]{20,}",
        "***",
        text,
    )
    text = re.sub(r"(Bearer\s+)[^\s`'\"]+", r"\1***", text)
    return text


if __name__ == "__main__":
    sys.stdout.write(mask(sys.stdin.read()))
