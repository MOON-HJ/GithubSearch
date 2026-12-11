# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

iOS 앱 GithubSearch(SwiftUI, 최소 iOS 18, Swift Testing). 앱 타깃·scheme `GithubSearch`, 테스트 타깃 `GithubSearchTests`. 기능 코드는 로컬 패키지 `Packages/GithubSearchKit`(target `Domain`, `DomainImpl`, `Data`, `DesignSystem`, `SearchFeature`와 각 `<이름>Tests`, `DesignSystem` 제외)에 두고 앱 타깃은 조립만 함. 앱 요구사항은 `req` skill로 받고, 작업 문서는 `ai/work/<id>/`에 둔다.

## 원칙

- 모든 작업은 GitHub 이슈를 먼저 발행한 뒤 시작함. 브랜치 이름, 커밋 제목 `(#<n>)`, PR 본문 `Closes #<n>`, `ai/work/<n>/`이 모두 그 이슈 번호를 씀
- 흐름: 작업당 `req` → `plan`(G1 설계, G2 계획) 한 번, 이슈마다 `tdd` → `pr`. 사람 확인은 G1·G2 한 번씩과 이슈마다 push·PR 생성, 머지 전 셀프리뷰 코멘트 검토, 머지 확인
- 결정 질문(아키텍처·설계·기술 선택·범위)은 3가지 안, 각 안의 이점·한계점, 추천안과 이유를 함께 `ai/work/<id>/questions.md`로 물음. 사실 확인·자료 요청·작업 이유는 채팅으로
- 설계·이슈 수는 과제 규모에 맞춤. 계층·protocol은 테스트 대체 지점에 필요한 만큼만, 위임만 하는 계층은 두지 않음
- `main`에 직접 커밋·push하지 않음. 모든 변경은 이슈 브랜치 → PR → squash 머지
- TDD. 리뷰 지적은 별도 subagent(`refuter`)가 반증한 뒤 살아남은 것만 반영
- 이해 부채를 줄임: PR·커밋은 처음 보는 사람이 읽을 수 있게, 한 번에 읽을 크기로. PR 작업 이유는 사람에게 물어 그 답으로 씀
- 수동 확인 항목은 확인 전까지 `unverified`. 코드 검토만으로 통과 처리하지 않음
- subagent가 `status: blocked|failed`를 돌려주면 사람에게 묻고 멈춤
- 외부 동작(이슈 발행, push, PR 생성, 머지)은 사람 확인 뒤 실행

## 코딩 규칙

- 들여쓰기 공백 2칸, 탭 문자 금지. `.editorconfig`와 `project.pbxproj` main group(`indentWidth = 2; tabWidth = 2; usesTabs = 0;`)에 같은 값. 예외: `*.py` 4칸, `*.pbxproj`·`Makefile`은 탭
- 주석은 최소화. 예외로 protocol 선언·요구사항과 model 타입(도메인 모델·DTO struct·enum, 그 프로퍼티·case)에는 `///` 문서 주석으로 역할과 계약(보장, 실패·`throws` 조건, 단위·형식)을 씀. 이름을 되풀이하지 않음
- Red 테스트를 Green 단계에서 약하게 고치지 않음. 리팩터링과 동작 변경을 한 커밋에 섞지 않음

## 구조

```
.claude/skills/<name>/SKILL.md   # req, plan, tdd, pr — 순서·게이트만 관리, 읽고 쓰기는 subagent에 위임
.claude/agents/<name>.md         # planner, developer, verifier, reviewer, refuter, doc-writer, pr-writer
.claude/hooks/                   # log-prompt.sh, log-output.sh, mask.py (audit 자동 기록)
scripts/verify.sh                # G4 빌드·테스트
scripts/capture.sh               # 시뮬레이터 스크린샷 → ai/work/<id>/evidence/
Packages/GithubSearchKit/       # Domain ← DomainImpl·Data, Domain·DesignSystem ← SearchFeature(검색·검색 결과). DomainImpl은 앱 타깃만 import, 기능 모듈끼리 import 금지, Domain·DomainImpl은 SwiftUI·UIKit·URLSession·UserDefaults 금지
ai/inputs/                       # 사람이 준 자료 원문(<NN>-<종류>.md, 비밀값 가림)
ai/current-work                  # 현재 이슈 번호 한 줄(skill이 씀, 커밋 안 함)
ai/audit.md                      # 저장소 전체 audit 하나
ai/work/<id>/                    # requirements.md, questions.md, design.md, plan.md, evidence/(스크린샷), media/(데모 GIF·MOV)
README.md                        # 방문자용 7개 섹션. doc-writer만 생성·갱신
DEVELOPMENT.md                   # 아키텍처·결정·테스트·AI 활용·한계 5개 섹션. doc-writer만 생성·갱신
docs/                            # GitHub Pages 원본(Audit Viewer). main의 ai/audit.md를 열 때마다 불러옴
```

- `ai/`는 커밋함(`ai/current-work`, `ai/.last-*` 제외). `.gitattributes`에 `ai/audit.md merge=union`
- `GithubSearch/`·`GithubSearchTests/`는 폴더 동기화 그룹(`PBXFileSystemSynchronizedRootGroup`)이라 파일만 추가하면 타깃에 들어감. pbxproj를 고칠 필요 없음. 로컬 SPM 패키지는 예외(아래 "명령")

## 명령

```sh
scripts/verify.sh                                   # G4: build-for-testing(경고=오류) → 시뮬레이터 부팅 → test-without-building → 번들별 실행 수 검사
DEST="platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0" scripts/verify.sh   # 기본값: SCHEME=GithubSearch, DEST=iPhone 18 Pro·OS=latest, EXPECTED_TEST_BUNDLES=GithubSearchTests DomainTests DataTests SearchFeatureTests
scripts/capture.sh <id> <화면이름>                   # 부팅된 시뮬레이터 스크린샷
node --test "docs/tests/*.test.js"                  # Audit Viewer 파서 테스트(docs/는 GitHub Pages 원본)
```

- 단일 테스트(먼저 `build-for-testing` 필요): `xcodebuild test-without-building -scheme GithubSearch -destination "$DEST" -only-testing:<번들>/<TestSuite>/<testFunction>()`(번들 예: `GithubSearchTests`, `DomainTests`)
- 패키지 target을 더하면 `Package.swift`, 앱 타깃 product 의존(pbxproj), scheme 테스트 등록, `EXPECTED_TEST_BUNDLES`를 함께 고침
- `verify.sh` 환경 변수: `SCHEME`, `DEST`(`id=` 우선, 없으면 name·OS로 UDID 선택, `OS=latest`는 최신 런타임), `EXPECTED_TEST_BUNDLES`(쉼표·공백 구분), `BUILD_TIMEOUT`(600)·`BOOT_TIMEOUT`(180)·`TEST_TIMEOUT`(300)
- 로그: `ai/.last-build.log`, `ai/.last-test.log`, 결과 번들 `ai/.last-test.xcresult`. 시간 초과·러너 멈춤은 종료 코드 124. 스크립트 안에서 재시도하지 않음
- 경고 0: 증분 빌드는 경고를 다시 출력하지 않으므로 `SWIFT/GCC_TREAT_WARNINGS_AS_ERRORS=YES`, 링커는 `-Xlinker -fatal_warnings`로 오류화. 로컬 SPM 패키지 때문에 `SWIFT_SUPPRESS_WARNINGS=NO`도 함께 넘김(`-suppress-warnings`와 충돌). `-Wl,` 형식은 패키지 테스트 번들 링크에서 거부됨
- 테스트 번들을 더하면 `EXPECTED_TEST_BUNDLES`와 CI `env`를 함께 고침. 테스트 0개여도 `test-without-building`은 성공하므로 번들별 실행 수로 판정함
- 로컬 SPM 패키지 test target은 scheme `BuildActionEntries`에 `buildForTesting = "YES"`(`BuildableIdentifier = "primary"`, `ReferencedContainer = "container:<패키지 경로>"`)와 pbxproj main group 폴더 참조(`lastKnownFileType = wrapper`, `name` 없이 `path`만)가 모두 있어야 돔. 빠지거나 다르면 오류 없이 건너뜀
- 기다리기: `verify.sh`는 백그라운드로 실행하고 완료 알림을 기다림. `pgrep -f verify.sh` 폴링 금지(자기 자신을 찾음). 같은 검증을 겹쳐 돌리지 않음
- 러너 멈춤(`hung before establishing connection`, `failed to bless service hub`): ① `xcrun simctl shutdown all` ② CoreSimulator 서비스 재시작(`killall -9 com.apple.CoreSimulator.CoreSimulatorService`)은 다른 세션 시뮬레이터도 끄므로 사람 확인 뒤에만 ③ `verify.sh` 1회만 재실행 ④ 또 실패하면 `unverified`로 두고 CI로 판정

## 워크플로우

| # | 단계 | skill | 산출물 | 사람 개입 |
|---|---|---|---|---|
| 0 | 이슈 발행 | `gh issue create` | 작업 이슈 | 발행 확인 |
| 1 | 요구사항 | `req` | `ai/inputs/`, `requirements.md`(Given/When/Then), `questions.md` | 자료 제공, 질문지 답변 |
| 2 | 설계 | `plan` 전반 | `design.md` | 질문지 답변, G1 |
| 3 | 계획 | `plan` 후반 | `plan.md`, 이슈 | G2와 이슈 발행 |
| 4 | 구현 | `tdd` | 기능별 커밋, 자체 리뷰 | 막혔을 때만 |
| 5 | PR·머지 | `pr` | README·DEVELOPMENT.md·도식, PR, 셀프리뷰 코멘트, 머지 | 작업 이유 답변, push·PR 확인, 리뷰 코멘트 검토·반영 선택, 머지 확인 |

- 이슈마다 4~5단계 반복. 작은 변경(문구·설정 몇 줄)은 이슈 → `tdd` → `pr`. 버그는 재현 테스트부터. 구조(계층·protocol·의존 방향)가 바뀌면 작아도 설계 단계를 거침
- 브랜치: `main` 최신에서 `<접두사>/<이슈번호>-<slug>`. 최신화는 `main` 위로 rebase, 머지는 squash
- 이슈 하나 = 브랜치 하나 = PR 하나 = 의도 하나. 크기 상한 변경 400줄·파일 15개(생성 파일·`ai/work/**`·`ai/audit.md` 제외). 넘으면 이슈를 나눔
- 이슈·PR 생성 시 `--assignee @me`와 종류 라벨 하나. PR 라벨 = 연결 이슈 라벨. 지정 실패 시 라벨을 새로 만들지 않고 멈춤

| # | 라벨 | 커밋 type | 브랜치 접두사 |
|---|---|---|---|
| 1 | `feature` | `feat` | `feat/` |
| 2 | `bug` | `fix` | `fix/` |
| 3 | `refactor` | `refactor` | `refactor/` |
| 4 | `test` | `test` | `test/` |
| 5 | `docs` | `docs` | `docs/` |
| 6 | `chore` | `chore` | `chore/` |
| 7 | `harness`(`.claude/`, `scripts/`, CI, PR 템플릿) | `chore` | `chore/` |

- 한 작업 트리에서는 세션 하나만 커밋·push·브랜치 전환. 여러 세션이면 `.claude/worktrees/` 워크트리를 씀
- 이슈 없이 시작된 작업을 발견하면 멈추고 사람 확인 뒤 이슈 발행. 그동안의 `**Issue**: unassigned` audit 항목은 고치지 않음
- 범위 밖 하네스 변경(`scripts/`, CI, `.claude/`)이 필요해지면 그 자리에서 물음. 기본안은 별도 `harness` 이슈를 먼저 머지하고 작업 브랜치를 rebase
- CI(`.github/workflows/ci.yml`): ready PR(draft 제외)과 `push: main`에서 `[self-hosted, macOS]` 러너가 `scripts/verify.sh` 실행. 잡 `verify`가 필수 상태 검사. `main` 보호: PR 필수, CI·최신 브랜치 필수, 선형 이력, 강제 push·삭제 금지

## 질문지(`ai/work/<id>/questions.md`)

- 작업마다 파일 하나(`# 질문지: <id>`, 맨 위 `상태: open|resolved`), 번호 `Q1`, `Q2`… 이어 붙임. `requirements.md`의 미결 질문은 `Q<n>` 번호로만 적음
- 질문마다 맥락, 기다리는 작업, A/B/C안(이점·한계점·영향도 상|중|하, 추천 표시)과 기타, 추천 이유, 답변, 반영 결과
- 질문지는 G1·G2·G6 승인과 외부 동작 확인을 대신하지 않음
- 답을 기다리는 동안 영향 없는 작업은 계속함. 진행할 것이 없으면 질문별 한 줄 요약과 파일 경로를 남기고 턴 종료(파일 폴링 금지)
- 채팅 답("Q1 A안")은 파일에 옮겨 적고 audit에 `DECISION_RECORDED`로 남김
- 열린 질문 5개 초과 시 멈추고 범위부터 정리. "일단 진행" 지시 시 추천안으로 잠정 진행하고 `TODO(Q<n>)`를 남김(영향도 상은 제외)
- 열린 질문이 남으면 `plan`은 `req`로 되돌리고, `pr`은 알리고 멈춤

## 커밋·PR 규칙

- 커밋 제목 `<type>: <요약> (#<id>)`, 본문은 왜 바꿨는지 1~3줄. 한 커밋 한 의도
- 순서: ① md 문서(requirements·questions·design·plan·README·DEVELOPMENT) ② 기능별 커밋(구현+테스트, 커밋마다 빌드 유지) ③ 브랜치 마지막에 audit 커밋 하나
- 리뷰 지적 수정은 기존 커밋을 고치지 않고 `fix:` 커밋 추가, 본문 첫 줄 `리뷰 지적: <요약>`
- audit 커밋: `ai/audit.md` 하나만 담은 `docs: audit 기록 (#<id>)`를 push 직전 맨 끝에. 다른 커밋에 audit 파일을 넣지 않음. rebase 충돌 시 두 쪽 항목을 모두 남김. push 뒤 커밋을 더하려면 `git reset HEAD~1`로 audit 커밋을 풀고 새 커밋 뒤에 다시 만든 다음, 사람 확인 뒤 `--force-with-lease`
- PR 본문 5개 섹션(`.github/pull_request_template.md`): 작업내용(`Closes #<id>`), 배경·결정 이유(배경은 사람 답변), 작업해결 방법(도식·읽는 순서·리뷰어가 볼 곳), 결과물(스크린샷), 테스트 실행 결과(`unverified`, 체크 안 한 완료 기준과 이유)
- 도식: PR "작업해결 방법"과 DEVELOPMENT.md "1. 아키텍처"에 Mermaid 코드 블록(노드 10개 안팎, 실제 타입·파일 이름). 설명을 더하지 않는 변경은 "도식 생략: <이유>"
- 스크린샷은 브랜치에 커밋하고 커밋 sha로 참조(`blob/<sha>/ai/work/<id>/evidence/<화면>.png?raw=true`). 브랜치 이름 링크는 squash 뒤 깨짐

## 게이트

| # | 게이트 | 위치 | 통과 조건 | 판정 |
|---|---|---|---|---|
| 1 | G1 설계 | `plan` 전반 끝 | 이슈 있음, 수용 기준 판정 가능, 열린 질문 0, `design.md`에 구조도·구성 요소 표·테스트 대체 지점·결정별 3안과 사람 선택, 수용 기준마다 담당 구성 요소, 규모 점검 통과 | 사람 |
| 2 | G2 계획 | `plan` 끝 | G1 통과, 수용 기준이 이슈에 연결, 이슈별 테스트 목록, 크기 상한 이하, 순서·의존 명시 | 사람 |
| 3 | G4 Green | `tdd` 안 | 이슈 브랜치, 새 테스트가 의도한 이유로 먼저 실패, 빌드 성공·경고 0, 기대 번들마다 1개 이상 실행, 전체 통과 | 자동(`verify.sh`) |
| 4 | G6 PR | `pr` 끝 | CI 녹색, 머지 전 셀프리뷰 코멘트와 사람 검토, PR 5개 섹션, 도식 또는 생략 이유, PR·이슈 assignee·같은 라벨, 이슈 완료 기준 체크, UI 변경 시 스크린샷, README 7개·DEVELOPMENT.md 5개 섹션·명령·경로 일치, 크기 상한, 사람 승인 | 자동+사람 |

- G4 같은 원인 3회 실패 시 사람 호출. G1 승인 뒤 구조를 바꾸려면 `design.md`를 고치고 G1을 다시 받음

## Audit(`ai/audit.md`)

- 저장소 전체 하나, 시간순 추가만(정정도 새 항목). 항목 머리 `## <제목>`, `**Timestamp**`(UTC), `**Issue**`(`ai/current-work` 값, 없으면 `unassigned`), `**Event**`
- `HUMAN_INPUT`(UserPromptSubmit hook), `AGENT_OUTPUT`(Stop hook)은 hook이 자동 기록. skill이 직접 쓰지 않음. `<task-notification`·`<system-reminder`·`<agent-message`로 시작하는 입력은 기록 안 함
- skill이 쓰는 이벤트: `DECISION_RECORDED`(Decision, Options, Rejected, Input Ref=`Q<n>`·HUMAN_INPUT Timestamp), `GATE_RESULT`(Gate, Result pass/fail/unverified, Evidence)
- `mask.py`가 임시 경로→`<tmp>`, `$HOME`→`~`, `/Users/<이름>`→`<user>`, GitHub·`sk-` 토큰과 `Bearer` 값→`***`로 가림. push 전 가림 누락 확인
- 이슈 발행·체크리스트·승인은 GitHub와 `HUMAN_INPUT`에 남으므로 따로 적지 않음

## 미정 사항

- CI 러너 Mac은 iOS 26.5 런타임만 있어 `ci.yml`에서 `DEST`를 iPhone 17 Pro로 지정. 러너의 Xcode 버전: 확인 필요
- 공개 저장소라 외부 기여자 fork PR 워크플로는 승인 뒤에만 돌게 Actions 설정 필요: 확인 필요
- 크기 상한 수치(400줄·15파일), 린트·커버리지 하한 도입 여부: 확인 필요
- 스크린샷 화면 진입 방법(수동 조작 또는 launch argument): 확인 필요
