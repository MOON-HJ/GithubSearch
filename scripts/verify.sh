#!/usr/bin/env bash
# G4 Green: 빌드 성공·경고 0, 기대 테스트 번들마다 실행된 테스트 1개 이상, 전체 테스트 통과.
# 단계마다 시간 제한을 두고 실패하면 바로 끝낸다. 시간 초과와 러너 멈춤은 종료 코드 124. 재시도는 호출자가 한다.
set -euo pipefail
cd "$(dirname "$0")/.."

SCHEME="${SCHEME:-GithubSearch}"
DEST="${DEST:-platform=iOS Simulator,name=iPhone 18 Pro,OS=latest}"
EXPECTED_TEST_BUNDLES="${EXPECTED_TEST_BUNDLES:-GithubSearchTests DomainTests DataTests SearchFeatureTests SearchResultFeatureTests}"
BUILD_TIMEOUT="${BUILD_TIMEOUT:-600}"
BOOT_TIMEOUT="${BOOT_TIMEOUT:-180}"
TEST_TIMEOUT="${TEST_TIMEOUT:-300}"
RESULT=ai/.last-test.xcresult
LOG=ai/.last-build.log
TEST_LOG=ai/.last-test.log

STEP_START=0
step() { STEP_START=$SECONDS; echo "== $1" >&2; }
step_done() { echo "== $1: $((SECONDS - STEP_START))초" >&2; }
fail() { echo "G4 fail: $1" >&2; exit "${2:-1}"; }

rm -rf "$RESULT"

# 빌드와 테스트가 같은 기기를 쓰도록 먼저 고른다. DEST의 id=가 있으면 그대로 쓰고, 없으면 name과 OS로 고른다. OS=latest나 OS 생략은 그 이름의 기기가 있는 가장 최신 iOS 런타임.
UDID=$(xcrun simctl list devices available -j | DEST="$DEST" /usr/bin/python3 -c '
import json, os, sys
d = dict(kv.strip().split("=", 1) for kv in os.environ["DEST"].split(",") if "=" in kv)
if d.get("id"):
    print(d["id"]); sys.exit()
name, want = d.get("name", ""), d.get("OS", "latest")
prefix = "com.apple.CoreSimulator.SimRuntime.iOS-"
best = None
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if not runtime.startswith(prefix):
        continue
    ver = runtime[len(prefix):]
    if want != "latest" and ver != want.replace(".", "-"):
        continue
    key = tuple(int(p) for p in ver.split("-") if p.isdigit())
    for dev in devices:
        if dev["name"] == name and (best is None or key > best[0]):
            best = (key, dev["udid"])
if best:
    print(best[1])
')
if [ -z "$UDID" ]; then
  echo "사용 가능한 iOS 시뮬레이터:" >&2
  xcrun simctl list devices available | grep -E '^-- iOS|^ +iPhone' >&2 || true
  fail "DEST에 맞는 시뮬레이터가 없음: $DEST"
fi

step "빌드"
# 증분 빌드는 이미 컴파일·링크된 결과의 경고를 다시 출력하지 않으므로, 컴파일러·링커 경고를 오류로 만들어 막는다.
# 로컬 SPM 패키지 target은 -suppress-warnings로 컴파일되어 -warnings-as-errors와 충돌하므로 억제를 끈다.
# 패키지 테스트 번들은 swiftc로 링크되어 -Wl, 형식을 받지 않으므로 -Xlinker로 넘긴다.
BUILD_STATUS=0
timeout "$BUILD_TIMEOUT" xcodebuild build-for-testing -scheme "$SCHEME" -destination "id=$UDID" \
  SWIFT_TREAT_WARNINGS_AS_ERRORS=YES GCC_TREAT_WARNINGS_AS_ERRORS=YES SWIFT_SUPPRESS_WARNINGS=NO \
  'OTHER_LDFLAGS=$(inherited) -Xlinker -fatal_warnings' >"$LOG" 2>&1 || BUILD_STATUS=$?
step_done "빌드"
[ "$BUILD_STATUS" -eq 124 ] && fail "빌드 시간 초과(${BUILD_TIMEOUT}초), 로그 $LOG" 124
if [ "$BUILD_STATUS" -ne 0 ]; then
  grep -E '(error|warning): ' "$LOG" | sort -u | head -20 >&2 || true
  fail "빌드 실패(종료 $BUILD_STATUS), 로그 $LOG" "$BUILD_STATUS"
fi

WARNING_PATTERN='^(warning: |[^ ].*: warning: )'
if grep -E "$WARNING_PATTERN" "$LOG" >/dev/null; then
  grep -E "$WARNING_PATTERN" "$LOG" | sort -u >&2
  fail "빌드 경고가 있음, 로그 $LOG"
fi

# 미리 부팅해 두면 테스트 단계의 소요 시간이 부팅이 아닌 러너 연결 시간만 남는다.
step "시뮬레이터 부팅($UDID)"
BOOT_STATUS=0
timeout "$BOOT_TIMEOUT" xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1 || BOOT_STATUS=$?
step_done "시뮬레이터 부팅"
[ "$BOOT_STATUS" -eq 124 ] && fail "시뮬레이터 부팅 시간 초과(${BOOT_TIMEOUT}초)" 124
[ "$BOOT_STATUS" -eq 0 ] || fail "시뮬레이터 부팅 실패(종료 $BOOT_STATUS)" "$BOOT_STATUS"

# 병렬 테스트는 기기 복제본을 새로 만들어 띄우므로 끄고, 부팅해 둔 기기 하나에서 실행한다.
step "테스트 실행"
TEST_STATUS=0
timeout "$TEST_TIMEOUT" xcodebuild test-without-building -scheme "$SCHEME" -destination "id=$UDID" \
  -parallel-testing-enabled NO -resultBundlePath "$RESULT" >"$TEST_LOG" 2>&1 || TEST_STATUS=$?
step_done "테스트 실행"
if grep -qE 'hung before establishing connection|failed to bless service hub' "$TEST_LOG"; then
  grep -E 'hung before establishing connection|failed to bless service hub|unable to connect to' "$TEST_LOG" | head -5 >&2 || true
  fail "테스트 러너가 시뮬레이터에 연결하지 못함, 로그 $TEST_LOG" 124
fi
[ "$TEST_STATUS" -eq 124 ] && fail "테스트 시간 초과(${TEST_TIMEOUT}초), 로그 $TEST_LOG" 124
if [ "$TEST_STATUS" -ne 0 ]; then
  grep -E 'error: |failed|Failing tests' "$TEST_LOG" | head -20 >&2 || true
  fail "테스트 실패(종료 $TEST_STATUS), 로그 $TEST_LOG" "$TEST_STATUS"
fi

# 실행 수 합계만 보면 scheme에서 빠진 테스트 번들을 못 잡으므로, 기대 번들마다 실행된 테스트가 1개 이상인지 본다.
SUMMARY_STATUS=0
xcrun xcresulttool get test-results tests --path "$RESULT" --compact \
  | EXPECTED="$EXPECTED_TEST_BUNDLES" /usr/bin/python3 -c '
import json, os, sys

def cases(node):
    if node.get("nodeType") == "Test Case":
        yield node
        return
    for child in node.get("children", []):
        yield from cases(child)

def bundles(node):
    if node.get("nodeType") == "Unit test bundle":
        yield node
        return
    for child in node.get("children", []):
        yield from bundles(child)

data = json.load(sys.stdin)
counts = {}
for root in data.get("testNodes", []):
    for bundle in bundles(root):
        ran = passed = skipped = 0
        for case in cases(bundle):
            if case.get("result") == "Skipped":
                skipped += 1
            else:
                ran += 1
                passed += case.get("result") == "Passed"
        counts[bundle.get("name", "")] = (ran, passed, skipped)

expected = os.environ["EXPECTED"].replace(",", " ").split()
missing = [b for b in expected if counts.get(b, (0, 0, 0))[0] < 1]
for name, (ran, passed, skipped) in sorted(counts.items()):
    print(f"  {name}: 실행 {ran}, 통과 {passed}, 건너뜀 {skipped}", file=sys.stderr)
ran = sum(c[0] for c in counts.values())
passed = sum(c[1] for c in counts.values())
skipped = sum(c[2] for c in counts.values())
if missing:
    print("G4 fail: 실행된 테스트가 0개인 기대 번들: " + ", ".join(missing), file=sys.stderr)
    sys.exit(1)
if ran < 1:
    print("G4 fail: 실행된 테스트가 0개", file=sys.stderr)
    sys.exit(1)
print(f"G4: 테스트 {ran}개 실행, {passed}개 통과, {skipped}개 건너뜀")
' || SUMMARY_STATUS=$?
[ "$SUMMARY_STATUS" -eq 0 ] || fail "결과 번들 판정 실패(기대 번들: $EXPECTED_TEST_BUNDLES), 결과 $RESULT"
