#!/usr/bin/env bash
# 부팅된 시뮬레이터 화면을 ai/work/<id>/evidence/<화면이름>.png로 저장한다.
# PR에서는 브랜치 이름이 아닌 커밋 sha로 참조한다(squash 뒤 브랜치 링크가 깨짐).
set -euo pipefail
cd "$(dirname "$0")/.."

ID="${1:?사용법: scripts/capture.sh <id> <화면이름>}"
NAME="${2:?사용법: scripts/capture.sh <id> <화면이름>}"
OUT="ai/work/$ID/evidence"
mkdir -p "$OUT"
xcrun simctl io "${UDID:-booted}" screenshot "$OUT/$NAME.png"
