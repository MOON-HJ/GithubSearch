# BOOTSTRAP.md: iOS 앱 개발용 AI 하네스 구성 지시서

> 빈 iOS(Swift) 저장소에서 하네스를 처음 구성할 때 쓰는 지시서다. 에이전트는 이 파일을 읽고 `CLAUDE.md`, `.claude/skills/`, `.claude/agents/`, `.claude/hooks/`, `.claude/settings.json`, `scripts/`, `.github/`(CI, PR 템플릿), `.gitignore`, `.editorconfig`, `ai/` 구조와 저장소 설정(라벨, 머지 방식, 브랜치 보호)을 만든다.
> 이 파일은 저장소에 커밋한다. 하네스를 어떤 지시로 만들었는지 이력에 남기기 위해서다(7장). 계속 필요한 규칙은 8장 대응 표에 따라 생성 파일로 옮기고, 생성 파일은 이 파일을 참조하지 않는다. 하네스 구성이 끝나면 별도 PR로 지운다.
> 앱 요구사항은 담지 않는다. 하네스를 만든 뒤 `req` skill로 받는다. 자리표시: `<owner>/<repo>`는 GitHub 저장소, `<App>`은 앱 타깃·scheme 이름(테스트 타깃은 `<App>Tests`), `<기기>`·`<OS>`는 설치된 시뮬레이터. 정하지 못한 값은 "확인 필요"로 표기했다.
> 경량 원칙: 절차와 기록은 사람이 결정하고 확인하는 지점에만 둔다. 규칙을 더하기 전에 그 규칙이 실제로 쓰일지, 다른 규칙과 겹치지 않는지 먼저 본다.

## 1. 개요

### 1.1 원칙

- 모든 작업은 GitHub 이슈를 먼저 발행한 뒤 시작함. 브랜치 이름, 커밋 제목의 `(#<n>)`, PR 본문 `Closes #<n>`, `ai/work/<n>/` 폴더가 모두 그 이슈 번호를 씀
- 작업 하나에 요구사항·설계·계획은 한 번(`req` → `plan`, G1 설계와 G2 계획), 이슈마다 구현 → PR 두 단계(`tdd` → `pr`). 사람 확인은 G1·G2 한 번씩과 이슈마다 한 번(push·PR·머지 묶음)
- 결정 질문(아키텍처·설계·기술 선택·범위)은 항상 3가지 안과 각 안의 이점·한계점, 추천안과 이유를 함께 제시함. 결정 질문은 저장소 안 질문지(`ai/work/<id>/questions.md`, 4장 "질문지")로 묻고 답을 받음. 자료 요청·작업 이유 같은 사실 확인 질문은 예외
- 설계와 이슈 수는 과제 규모에 맞춤. 계층·protocol은 테스트 대체 지점에 필요한 만큼만 두고, 위임만 하는 계층은 만들지 않음. 아키텍처는 이슈를 나누기 전에 따로 승인받음(G1)
- 모든 변경은 브랜치에서 커밋하고 PR로 올려 머지함. `main`에 직접 커밋·push하지 않음. 하네스 구성도 같음. 예외는 빈 저장소의 첫 커밋 하나뿐임(7장 "빈 저장소 첫 커밋")
- 테스트를 먼저 씀(TDD). 리뷰 지적은 별도 subagent가 반증한 뒤 살아남은 것만 반영함
- 코드 들여쓰기는 한 단계에 공백 2칸이고 탭 문자는 쓰지 않음(tab width 2). `.editorconfig`와 Xcode 프로젝트 설정에 같은 값을 넣음(1.2절)
- 주석은 최소화하되 protocol과 model은 예외로 Swift 문서 주석(`///`)을 닮. 대상은 protocol 선언과 요구사항, model 타입(도메인 모델·DTO처럼 데이터를 나타내는 struct·enum)과 그 프로퍼티·case. 역할과 계약(보장하는 것, 실패·`throws` 조건, 단위·형식)을 쓰고 이름을 되풀이하지 않음. 그 밖의 코드는 코드로 드러나지 않는 제약이 있을 때만 주석을 닮
- 이해 부채(AI가 만든 변경을 사람이 나중에 읽고 이해하지 못해 쌓이는 비용)를 줄임. PR과 커밋은 처음 보는 사람이 이해할 수 있게 쓰고, 한 번에 읽을 수 있는 크기로 나눔. PR의 작업 이유는 사람에게 물어 그 답으로 씀. PR 본문과 README에는 변경·구조를 보여주는 도식을 넣음(4장 "도식")
- 사람 입력과 에이전트 응답은 hook이 저장소 하나의 `ai/audit.md`에 이슈 번호를 붙여 자동으로 남김(AI 활용 기록, 6장)
- 수동 확인 항목은 확인 전까지 `unverified`. 코드 검토만으로 통과 처리하지 않음
- subagent가 `status: blocked` 또는 `failed`를 돌려주면 skill은 사람에게 묻고 멈춤
- 외부로 나가는 동작(이슈 발행, push, PR 생성, 머지)은 사람 확인 뒤 실행

### 1.2 디렉터리 구조

```
CLAUDE.md                  # 에이전트 공통 규칙
.editorconfig              # 들여쓰기 공백 2칸(탭 문자 금지)
.gitattributes             # ai/audit.md merge=union(6장)
README.md                  # 프로젝트 문서(doc-writer만 생성·갱신)
.claude/
  skills/<name>/SKILL.md   # req, plan, tdd, pr(2장)
  agents/<name>.md         # planner, developer, verifier, reviewer, refuter, doc-writer, pr-writer(3장)
  settings.json            # UserPromptSubmit·Stop hook 등록(6장)
  hooks/log-prompt.sh      # 사람 입력을 ai/audit.md에 HUMAN_INPUT으로 추가
  hooks/log-output.sh      # 턴 마지막 에이전트 응답을 ai/audit.md에 AGENT_OUTPUT으로 추가
  hooks/mask.py            # 두 hook이 기록 전에 경로·토큰을 가림
scripts/verify.sh          # G4 빌드·테스트(5장)
scripts/capture.sh         # 시뮬레이터 스크린샷(5장)
ai/inputs/                 # 사람이 준 작업 자료 원문(ai/inputs/<NN>-<종류>.md)
ai/current-work            # 현재 작업 id 한 줄(skill이 씀, 커밋하지 않음)
ai/audit.md                # 저장소 전체 audit 하나, 항목마다 Issue 필드(6장)
ai/work/<id>/              # requirements.md, questions.md, design.md, plan.md, evidence/
.github/workflows/ci.yml   # ready PR(draft 제외)과 push: main에서 verify.sh 실행
.github/pull_request_template.md  # PR 본문 5개 섹션
```

- `<id>`는 GitHub 이슈 번호. 하네스 구성처럼 처음부터 이슈가 없던 작업도 이슈를 먼저 발행해 그 번호를 씀
- `ai/`는 커밋함(`ai/current-work`, `ai/.last-*` 제외)
- `.gitignore`: `.DS_Store`, `.claude/settings.local.json`, `.claude/worktrees/`, `ai/current-work`, `ai/.last-test.xcresult/`, `ai/.last-build.log`, `ai/.last-test.log`, `DerivedData/`, `build/`, `*.xcresult`, `xcuserdata/`
- `.gitattributes`: `ai/audit.md merge=union` 한 줄. 여러 브랜치가 같은 파일 끝에 항목을 더해 rebase 때 충돌이 나므로 두 쪽 줄을 모두 남기게 함
- `.editorconfig`: `root = true`, `[*]`에 `charset = utf-8`, `end_of_line = lf`, `insert_final_newline = true`, `indent_style = space`, `indent_size = 2`, `tab_width = 2`. 예외로 `[*.py]`는 `indent_size = 4`(PEP 8), `[*.pbxproj]`와 `[Makefile]`은 `indent_style = tab`(Xcode가 탭으로 쓰는 형식, 탭이 문법인 형식)
- Xcode 프로젝트 설정: `project.pbxproj`의 main group(`PBXProject`의 `mainGroup`이 가리키는 `PBXGroup`)에 `indentWidth = 2;`, `tabWidth = 2;`, `usesTabs = 0;`. Xcode 설정 화면에서는 프로젝트 파일 인스펙터의 Text Settings에 해당함
- 앱·테스트 타깃 폴더가 폴더 동기화 그룹(`PBXFileSystemSynchronizedRootGroup`)이면 그 아래에 파일을 추가하면 pbxproj를 고치지 않아도 타깃에 들어감. 그룹 방식은 프로젝트를 확인하고 `CLAUDE.md` "명령"에 적음. 로컬 SPM 패키지는 이 규칙 밖이라 따로 등록해야 함(5장 "로컬 SPM 패키지")

## 2. Skill 구성

| # | 이름 | 트리거 예 | 하는 일 | 사람 확인 | 호출하는 subagent |
|---|---|---|---|---|---|
| 1 | `req` | "요구사항 정리", `/req <이슈>` | 자료 받기, `requirements.md`(Given/When/Then 수용 기준, 미결 질문은 `questions.md`). 열린 질문이 0이면 `plan`으로 | 자료 제공, 질문지 답변 | `planner` |
| 2 | `plan` | "계획 세워줘", `/plan <id>` | ① `design.md`(구조도, 구성 요소별 책임과 둔 이유, 결정마다 3가지 안, 결정 질문은 `questions.md`) → G1 ② `plan.md`(이슈별 테스트 목록·순서·크기·라벨) → G2 뒤 이슈 발행 | G1 설계 승인, G2 계획 승인과 이슈 발행 | `planner` |
| 3 | `tdd` | "구현해줘", `/tdd <이슈>` | 이슈 브랜치, Red → Green(G4), 기능별 커밋, 자체 리뷰(렌즈별 `reviewer`, 지적이 있으면 `refuter`), 끝나면 `pr`로 | 막혔을 때만 | `developer`, `verifier`, `reviewer`, `refuter` |
| 4 | `pr` | "PR 올려줘", `/pr` | 스크린샷, README·도식 갱신, 이슈 완료 기준 체크, 작업 이유 질문, PR 본문, audit 커밋, push·PR·CI·squash 머지(G6) | push·PR·머지(한 번) | `verifier`, `doc-writer`, `pr-writer` |

- skill은 순서와 게이트만 관리하고, 읽고 쓰는 일은 subagent에 맡김
- skill 파일은 frontmatter(`name`, `description`에 트리거 문구)와 본문(번호 절차, "금지:" 한 줄)으로 짧게 씀
- 모든 skill은 시작할 때 이슈 번호를 확인하고, 없으면 멈추고 이슈 발행을 제안함. 현재 브랜치의 이슈 번호를 `ai/current-work`에 씀. hook은 이 값을 audit 항목의 Issue 필드로 씀
- `plan`은 시작할 때 질문지에 열린 질문이 남았으면 `req`로 되돌림. `pr`은 열린 질문이 있으면 알리고 멈춤
- 이슈 완료 기준 체크박스 갱신은 예외로 사람 확인 없이 `pr`이 함
- 검증을 기다릴 때는 `verify.sh`를 백그라운드로 돌리고 완료 알림을 기다림. 같은 검증을 겹쳐 돌리지 않음(5장 "기다리는 방법")

### SKILL.md 뼈대 예시

```markdown
---
name: tdd
description: 이슈 하나를 이슈 브랜치에서 developer로 Red → Green(G4) 구현하고, reviewer·refuter로 자체 리뷰한 뒤 기능별로 커밋하고 pr로 넘긴다. "구현해줘", "/tdd <이슈>"에 사용.
---
# tdd

1. 이슈 번호를 `ai/current-work`에 쓰고 `main` 최신에서 이슈 브랜치를 만든다.
2. 작업 단위마다 `developer`가 테스트를 먼저 쓰고(Red, 의도한 이유로 실패), 최소 구현을 한다. `verifier`로 `scripts/verify.sh`를 돌려 G4를 `GATE_RESULT`로 남긴다. 같은 원인 3회 실패면 사람을 부른다.
3. md 문서 → 기능별 커밋(구현과 테스트를 함께). `ai/audit.md`는 커밋하지 않는다.
4. 자체 리뷰: 렌즈별 `reviewer`를 병렬로 돌리고, 지적이 있을 때만 `refuter`로 반증한다. 살아남은 지적은 `fix:` 커밋으로 반영하고, 기각은 `DECISION_RECORDED`로 남긴다.
5. 묻지 않고 `pr`로 넘어간다.

금지: Red 테스트를 Green에서 약하게 고치지 않음. `main`에 커밋하지 않음. push하지 않음.
```

## 3. Subagent 구성

| # | 이름 | 책임 | 허용 도구(`tools`) | 쓰기 범위 | 모델(`model`) |
|---|---|---|---|---|---|
| 1 | `planner` | 요구사항 → 수용 기준·미결 질문, 설계(`design.md`), 이슈 분해(`plan.md`). 결정 질문은 3가지 안으로 `questions.md`에 씀. 과제 규모에 맞게 계층·이슈 수를 최소로. G1 승인 전에는 이슈를 나누지 않음 | Read, Grep, Glob, Write | `ai/work/`만 | 상위(`opus`) |
| 2 | `developer` | Red 테스트, Green 최소 구현·정리, md → 기능별 커밋, 리뷰 지적은 `fix:` 커밋 | Read, Grep, Glob, Write, Edit, Bash | 소스·테스트·해당 작업 md, 이슈 브랜치 커밋만(push 안 함) | 상위(`opus`) |
| 3 | `verifier` | `verify.sh`·`capture.sh` 실행과 요약(단계별 소요 초, 번들별 실행 수, 실패 원인 줄), 러너 멈춤 시 처방 절차(5장), 이슈 완료 기준 항목별 판정과 근거 | Read, Bash(`verify.sh`, `capture.sh`, `gh issue view`, `xcrun`, CoreSimulator 서비스 재시작) | 없음 | 저비용(`haiku`) |
| 4 | `reviewer` | 렌즈 1개로 diff를 적대적으로 검토, 실패 시나리오 있는 지적만 | Read, Grep, Glob, Bash(git 조회) | 없음 | 상위(`opus`) |
| 5 | `refuter` | 지적 1개가 실제 문제가 아님을 입증 시도, 신뢰도 0~100과 파일:줄 근거 | Read, Grep, Glob, Bash(git 조회) | 없음 | 중간(`sonnet`) |
| 6 | `doc-writer` | 코드와 작업 문서 기준으로 README 10개 섹션(4장 "README 구성") 작성·갱신, 불일치 보고 | Read, Grep, Glob, Write, Edit | `README.md`만 | 중간(`sonnet`) |
| 7 | `pr-writer` | PR 제목·본문 5개 섹션(작업해결 방법에 도식), 라벨·assignee 값 준비 | Read, Bash(git, gh 조회) | 없음(본문 파일만) | 중간(`sonnet`) |

- 입출력: skill이 목표·범위·참조 파일·금지 사항을 프롬프트에 적고, subagent는 마지막에 `status: ok|blocked|failed`, 산출물 경로, 확인 필요 사항을 돌려줌
- `developer`는 Red 테스트를 약하게 고치지 않고, 리팩터링과 동작 변경을 한 커밋에 섞지 않음. 들여쓰기·문서 주석 규칙(1.1절)을 따름
- `reviewer`는 작성 맥락 없이 diff와 `requirements.md`만 받음. 렌즈는 correctness, concurrency, test-quality, requirements. correctness 렌즈는 protocol·model 문서 주석이 빠졌거나 코드의 계약과 어긋나는지도 봄
- `reviewer` 렌즈별로 보는 것: correctness는 로직 오류·경계값·오류 처리, concurrency는 actor·MainActor 격리·데이터 경쟁·취소·순서, test-quality는 Red가 의도한 이유로 실패하는지·단언 강도·대체 지점이 실제 동작을 가리지 않는지, requirements는 수용 기준 누락·범위 밖 구현. 지적은 `파일:줄`, 문제 한 줄, 실패 시나리오(입력·상태 → 잘못된 결과). 실패 시나리오를 못 쓰면 지적하지 않고 취향 문제는 내지 않음
- `refuter`는 호출부·타입 제약·테스트·상위 방어를 추적해 `verdict: real|not-real`과 신뢰도를 돌려줌. 반증하지 못하면 지적이 살아남음
- `verifier`는 결과를 해석해 통과로 바꾸지 않음. 실행하지 못한 것은 `unverified`. CoreSimulator 서비스 재시작은 다른 세션의 시뮬레이터도 끄므로 직접 하지 않고 `status: blocked`와 원인 줄을 돌려줌. skill이 사람 확인을 받은 뒤 다시 호출함
- `doc-writer`·`pr-writer`는 코드와 사람의 답에서 확인한 사실만 씀. 작업 이유를 추정하지 않음
- `pr-writer`의 Bash는 git·gh 조회용이고, 결과는 호출자가 지정한 본문 파일 하나에만 씀

## 4. 워크플로우

| # | 단계 | skill | 산출물 | 사람 개입 |
|---|---|---|---|---|
| 0 | 이슈 발행 | 없음(`gh issue create`) | 작업 이슈 | 발행 확인 |
| 1 | 요구사항 | `req` | `ai/inputs/`, `requirements.md`, `questions.md` | 자료 제공, 질문지 답변 |
| 2 | 설계 | `plan` 전반 | `design.md`, `questions.md` | 질문지 답변, G1 승인 |
| 3 | 계획 | `plan` 후반 | `plan.md`, 이슈 | G2 승인과 이슈 발행(한 번) |
| 4 | 구현 | `tdd` | 기능별 커밋, 자체 리뷰 결과 | 막혔을 때만 |
| 5 | PR·머지 | `pr` | README·도식, PR, 머지 | 작업 이유 답변, push·PR·머지 확인(한 번) |

- 이슈마다 4~5단계를 반복함
- 작은 변경(문구·설정 몇 줄)은 1~3단계 없이 이슈 발행 → `tdd` → `pr`. 버그 수정은 재현 테스트부터. 구조(계층·protocol·의존 방향)가 바뀌는 변경은 작아도 2단계를 거침
- 브랜치: `main` 최신에서 `<접두사>/<이슈번호>-<slug>`. 접두사는 아래 라벨 표를 따름
- `req`·`plan`의 md 문서(`requirements.md`, `design.md`, `plan.md`)도 브랜치에서 커밋하고 첫 이슈 PR에 올림
- PR 본문 `Closes #<n>`, 최신화는 `main` 위로 rebase, 머지는 squash
- 한 작업 트리에서는 세션 하나만 커밋·push·브랜치 전환을 함. 여러 세션이면 세션마다 워크트리(`.claude/worktrees/`, 커밋하지 않음)를 씀
- 이슈 없이 시작된 작업을 발견하면 멈추고 사람 확인 뒤 이슈를 발행함. push 전이면 브랜치 이름과 `ai/work/<id>/`를 이슈 번호로 바꿈. 그동안 `**Issue**: unassigned`로 남은 audit 항목은 고치지 않음(추가만 함)
- 사람이 정한 범위를 넘는 하네스 변경(`scripts/`, CI, `.claude/`)이 작업 중 필요해지면 그 자리에서 사람에게 물음. 기본안은 `harness` 이슈를 따로 발행해 먼저 머지하고 작업 브랜치를 그 위로 rebase하는 것. 작업 PR에 넣기로 정하면 그 결정을 질문지와 `plan.md`에 적음

### 작업 자료 받기(`req`의 첫 단계)

- 사람에게 한 번에 묻는 질문: 요구사항·안내 문서, 평가 기준, 디자인 자료, API 문서·인증, 기한, 기술 제약(최소 iOS, UI 프레임워크, 외부 의존성), 저장소 공개 범위와 이슈·PR 관리 방식
- 받은 자료는 원문 그대로 `ai/inputs/<NN>-<종류>.md`에 둠. 비밀값·개인 정보는 저장 전에 가림
- 빠진 자료는 가정하지 않고 다시 물음. 모른다고 하면 "확인 필요"로 질문지(`questions.md`)에 넣음. 열린 질문이 남으면 설계로 넘어가지 않음

### 질문지(`ai/work/<id>/questions.md`)

결정 질문은 이 저장소의 작업 폴더에 있는 질문지 하나에 모아 묻는다. 저장소 밖(개인 노트, 다른 도구)에 두지 않는다. 결정 기록이 코드·PR과 함께 남고, 리뷰어가 같은 저장소에서 결정 맥락을 따라갈 수 있게 하기 위해서다.

- 대상: 결정 질문(요구사항 해석·범위·아키텍처·설계·기술 선택)과 `requirements.md`의 미결 질문. 미결 질문은 `requirements.md`에 질문지 번호(`Q<n>`)로만 적고 본문은 질문지에 둠
- 대상 아님(그 자리에서 채팅으로 확인): 코드·문서를 읽으면 답이 나오는 사실, 자료 요청, 작업 이유, 외부 동작(이슈 발행, push, PR, 머지) 확인, G1·G2·G6 승인. 질문지는 승인 게이트를 대신하지 않음
- 파일은 작업마다 하나. 없으면 `# 질문지: <id>`로 만들고, 번호(`Q1`, `Q2`…)는 이어 붙임
- 답을 기다리는 동안 영향 없는 작업은 계속하고, 답이 필요한 부분만 보류함. 진행할 것이 없으면 질문별 한 줄 요약(질문, 추천안, 영향도)과 파일 경로를 채팅에 남기고 턴을 끝냄. 파일을 폴링하지 않음
- 답변: 사람이 파일에서 선택지를 체크하거나 채팅으로 답함("Q1 A안"). 채팅 답은 skill이 파일에 옮겨 적음. 답은 audit에 `DECISION_RECORDED`로 남기고 Input Ref에 질문 번호를 적음
- 반영 뒤 "반영 결과"에 무엇을 어떻게 바꿨는지 한 줄. 열린 질문이 0이면 맨 위 상태를 `resolved`로 바꿈
- 한 번에 열린 질문이 5개를 넘으면 멈추고 사람과 범위를 먼저 정리함(요구사항이 덜 여문 신호)
- 사람이 "일단 진행"을 지시하면 추천안을 잠정안으로 진행하고 그 자리에 `TODO(Q<n>)`를 남김. 영향도 상 질문은 잠정 진행하지 않음
- 커밋: 질문지는 md 문서 커밋에 포함함(audit 커밋이 아님)

```markdown
# 질문지: <id>

상태: open

## Q1. <질문 한 줄>
- 맥락: <왜 갈렸는지, 무엇을 확인해 봤는지 2~3줄>
- 기다리는 작업: <보류된 부분, 없으면 "없음">
- 선택지:
  - [ ] A안: <내용> **(추천)**
    - 이점: <...> / 한계점: <...> / 영향도 상|중|하: <고르면 무엇이 달라지는지>
  - [ ] B안: <내용>
    - 이점: <...> / 한계점: <...> / 영향도: <...>
  - [ ] C안: <내용>
    - 이점: <...> / 한계점: <...> / 영향도: <...>
  - [ ] 기타:
- 추천 이유: <한 줄>
- 답변:
- 반영 결과:
```

### 아키텍처 설계(`plan`의 전반, G1)

- `design.md`에 담는 것: 구조도(Mermaid, 계층과 주요 타입의 의존 방향), 화면 흐름도, 구성 요소 표(계층·protocol·주요 타입마다 책임 한 줄과 둔 이유 한 줄), 테스트 대체 지점(무엇을 무엇으로 바꿔 테스트하는지), 결정 기록(안 3가지, 이점·한계점, 추천안, 사람의 선택)
- 추천안은 요구사항을 만족하는 가장 단순한 구조로 냄. 더 복잡한 안을 고르면 그 이유를 결정 기록에 적음
- 규모 점검: 둔 이유를 한 줄로 쓰지 못하는 계층·protocol은 뺌. 호출을 넘기기만 하는 계층은 두지 않음. 화면 수와 수용 기준 수에 견줘 구성 요소 수가 과하면 사람에게 알림
- G1 승인 전에는 이슈를 나누지 않고 구현을 시작하지 않음. 승인 뒤 구조를 바꾸려면 `design.md`를 고치고 G1을 다시 받음
- README 구조도는 `design.md`의 구조도를 바탕으로 `doc-writer`가 실제 코드에 맞춰 둠

### 이슈·PR 단위(`plan`의 후반, G2)

- 이슈 하나 = 브랜치 하나 = PR 하나 = 의도 하나
- 크기 상한: 변경 400줄·파일 15개 이하(생성 파일(`*.pbxproj`·`*.xcscheme`·에셋 카탈로그)과 `ai/work/**`, `ai/audit.md` 제외, 수치 확인 필요). 넘으면 이슈를 나눔
- 리팩터링, 기능, 대규모 테스트 보강은 다른 PR
- 상위 이슈 연결: 부모 본문 task list `- [ ] #<자식>`과 자식 본문 맨 위 "상위: #<부모>"
- 범위 안의 새 작업이나 상한을 넘는 일이 구현 중 생기면 사람 확인 뒤 새 이슈로 발행함. 요구사항 밖이면 `req`·`plan`으로 되돌림
- 설계 변경으로 이슈·PR을 접을 때: 각각 닫는 이유 코멘트를 남기고 이슈는 not planned로 닫음(`gh issue close <n> --reason "not planned" --comment <이유>`). 그 PR에 있던 md 문서 커밋은 고친 계획의 다음 이슈 PR 첫 커밋으로 옮김. 부모 이슈 task list도 함께 고침

이슈 본문 작성 원칙:

- 두괄식. 처음 보는 사람이 첫 두 섹션만 읽어도 왜·무엇을 알 수 있게 씀
- 왜·무엇·어떻게를 섹션으로 나눔. 섹션 순서 `## 왜 하나요` → `## 무엇을 하나요` → `## 어떻게 하나요` → `## 완료 기준` → `## 테스트`. 쓸 내용이 없는 섹션은 뺌
- 완료 기준은 `- [ ] ` 한 줄에 판정 가능한 항목 하나. 사람이 봐야 하는 항목은 끝에 `(수동)`
- 메타데이터(브랜치, 라벨, 연결 수용 기준, 예상 규모, 설계 문서 절, 관련 결정 `Q<n>`)는 본문 끝 `---` 아래 `### 참고 정보`에 모음
- 맨 위에 관계 줄: `상위: #<부모>`, 선행 이슈가 있으면 `선행: #<n>`
- 약어와 괄호 설명은 줄이고, 내부 용어는 처음 나올 때 풀어 씀

```markdown
상위: #<부모>
선행: #<n>

## 왜 하나요
<이 이슈가 없으면 무엇이 안 되는지 1~2문장>

## 무엇을 하나요
<바뀌는 결과 1~3줄>

## 어떻게 하나요
<접근 방식 1~3줄>

## 완료 기준
- [ ] <판정 가능한 항목>
- [ ] <사람이 봐야 하는 항목> (수동)

## 테스트
- <테스트 이름과 확인하는 것>

---
### 참고 정보
- 브랜치: `<접두사>/<n>-<slug>`, 라벨: `<라벨>`
- 연결 수용 기준: <번호>, 예상 규모: <줄·파일 수>
- 설계: `ai/work/<id>/design.md` <절>, 결정: Q<n>
```

### Assignee·라벨(발행·PR 생성 때 자동 지정)

- 이슈·PR을 만들 때 `--assignee @me`와 종류 라벨 하나를 함께 지정함. 따로 묻지 않고 발행·생성 확인 때 값을 같이 보여줌. `@me`가 저장소 소유자인지 `gh auth status`로 확인함

| # | 라벨 | 붙이는 경우 | 커밋 type | 브랜치 접두사 |
|---|---|---|---|---|
| 1 | `feature` | 새 기능, 동작 추가·변경 | `feat` | `feat/` |
| 2 | `bug` | 버그 수정 | `fix` | `fix/` |
| 3 | `refactor` | 동작을 바꾸지 않는 구조 개선 | `refactor` | `refactor/` |
| 4 | `test` | 테스트만 보강 | `test` | `test/` |
| 5 | `docs` | 문서만 변경(README 등) | `docs` | `docs/` |
| 6 | `chore` | 설정·의존성·빌드 등 앱 동작과 무관한 정리 | `chore` | `chore/` |
| 7 | `harness` | 하네스 자체 변경(`.claude/`, `scripts/`, CI, PR 템플릿) | `chore` | `chore/` |

- 이슈 라벨은 그 이슈 자체의 성격으로 고름. 섞이면 이슈를 나눔. PR 라벨 = 연결 이슈 라벨(`gh issue view <n> --json labels -q '.labels[].name'`)
- 커밋 type과 라벨이 어긋나면 PR을 올리기 전에 사람에게 알림
- 지정이 실패하면 라벨을 새로 만들지 않고 멈춤. 빠졌으면 `gh issue edit`/`gh pr edit`의 `--add-assignee @me --add-label <라벨>`로 보충함

### 커밋 규칙

- 제목 `<type>: <요약> (#<id>)`, 본문은 왜 바꿨는지 1~3줄. 한 커밋 한 의도, 리팩터링과 동작 변경을 섞지 않음
- 순서: ① md 문서(`requirements.md`, `questions.md`, `design.md`, `plan.md`, README) ② 기능별 커밋(그 기능의 구현과 테스트를 함께) ③ 브랜치의 마지막에 audit 커밋 하나. 커밋마다 빌드가 깨지지 않게 함
- 리뷰 지적 수정은 기존 커밋을 고치지 않고 `fix:` 커밋을 뒤에 추가함. 본문 첫 줄 `리뷰 지적: <요약>`
- 커밋은 이슈 브랜치에만 올림. `main`에는 PR 머지로만 들어감

### audit 커밋

- audit 커밋은 브랜치마다 하나이고 그 브랜치의 마지막 커밋임. `ai/audit.md`는 작업 중 커밋하지 않고, push 직전에 `docs: audit 기록 (#<id>)` 커밋 하나로 맨 끝에 올림. hook이 턴마다 기록을 더하므로 작업 커밋에 섞으면 기록이 흩어짐
- 이 커밋에는 `ai/audit.md` 하나만 담음. 다른 이슈 번호가 붙은 항목(설계 변경, 이슈 재구성 중 기록)도 그대로 함께 올림. 다른 커밋에는 audit 파일을 넣지 않음
- rebase 중 `ai/audit.md` 충돌: `.gitattributes`의 `merge=union`으로 대부분 자동으로 풀림. 그래도 충돌이 나면 두 쪽 항목을 모두 남기고, 지우거나 순서를 고치지 않음
- push 뒤 커밋을 더해야 하면(CI 실패 등) 새 커밋을 만들기 전에 `git reset HEAD~1`로 audit 커밋을 풀고(기록은 작업 트리에 남음), 새 커밋 뒤에 audit 커밋을 다시 만든 다음 사람 확인 뒤 `--force-with-lease`로 push함
- 머지 뒤 생긴 기록은 다음 PR의 audit 커밋에 넣음

### PR 작성 원칙(이해 부채 줄이기)

- 무엇보다 왜와 맥락을 먼저 씀. 무엇은 한두 문장
- 작업 이유: `pr`은 본문을 쓰기 전에 "이 작업을 왜 하나요?"를 물음. 이슈·`requirements.md`에서 후보 2~3개를 주고 직접 입력도 받음. `pr-writer`는 그 답에 "(사람 답변)"을 붙여 씀
- 읽는 순서(md → 기능별 커밋, audit 커밋은 맨 끝)와 리뷰어가 꼭 볼 곳(위험, 확신 없는 부분, 자체 리뷰 지적과 처리)을 적음
- 핵심 결정과 버린 대안은 1~3개, 이유는 한 줄. 내부 용어는 처음 나올 때 풀어 씀. diff를 줄 단위로 다시 설명하지 않음

### 도식(PR 본문·README)

- PR 본문: "작업해결 방법" 섹션에 이 PR이 바꾼 부분이 드러나는 도식 하나. 변경 성격에 맞춰 타입·계층 의존 관계, 데이터·호출 흐름, 화면 전환, 상태 전이 중 하나를 고름
- README: "5. 아키텍처"에 앱 전체 구조도(계층·주요 타입 의존)와 화면 흐름도를 두고, 구조가 바뀌는 PR에서 함께 갱신함. 담당은 `doc-writer`
- 형식: GitHub가 그대로 렌더링하는 Mermaid 코드 블록(이미지 파일·외부 도구 없이 diff로 리뷰 가능). 노드는 10개 안팎, 이름은 실제 타입·파일 이름과 같게
- 예외: 도식이 설명을 더하지 않는 변경(문서 오탈자, 설정 값 한 줄)은 생략하고 PR 본문에 "도식 생략: <이유>" 한 줄
- 스크린샷(UI 변경 시 "결과물" 섹션)과는 별개로 둠

### README 구성(`doc-writer`)

제목은 `# <App>`, 섹션 제목과 순서는 아래로 고정한다. 섹션 제목과 본문 모두 한국어로 쓴다.

| # | 섹션 | 담는 것 | 근거 |
|---|---|---|---|
| 1 | `## 1. 개요` | 앱이 하는 일 두세 문장, 주요 화면, 기술 스택(최소 iOS, UI 프레임워크, 외부 의존성) | `requirements.md`, 프로젝트 설정 |
| 2 | `## 2. 데모` | 화면별 스크린샷(커밋 sha 링크)과 화면 흐름도 | `ai/work/<id>/evidence/` |
| 3 | `## 3. 요구 환경과 실행 방법` | Xcode·iOS 버전, 클론부터 실행까지의 명령, 필요한 설정(API 키 등) | 실제로 실행해 본 명령 |
| 4 | `## 4. 구현 기능` | 요구사항별 구현 여부 표(완료·부분·미구현), 요구사항 밖 추가 구현은 따로 표시 | `requirements.md` 수용 기준, 머지된 이슈 |
| 5 | `## 5. 아키텍처` | 구조도(Mermaid), 계층별 책임, 폴더 구조 | `design.md`, 실제 코드 |
| 6 | `## 6. 기술 결정` | 핵심 결정 표: 고른 안, 버린 안, 이유 한 줄 | `design.md` 결정 기록, `questions.md`, audit의 `DECISION_RECORDED` |
| 7 | `## 7. 테스트와 검증` | 테스트 실행 명령, 테스트 수와 범위, CI, 수동 확인 항목과 `unverified` | `scripts/verify.sh` 결과, CI |
| 8 | `## 8. AI 활용 개발` | 쓴 도구, 하네스 구성(skill·subagent·게이트) 요약, 사람이 결정한 것과 AI가 한 것의 구분, 프롬프트 기록 위치(`ai/audit.md`) | `CLAUDE.md`, audit |
| 9 | `## 9. 트레이드오프와 한계` | 알고도 남긴 한계, 미구현 항목과 이유, 시간이 더 있으면 할 일 | 이슈, PR 본문, 사람 답변 |
| 10 | `## 10. 문서` | 요구사항·질문지·설계·계획·audit·이슈·PR로 가는 링크 | 저장소 경로 |

- 하네스 구성 때는 10개 제목을 모두 두고, 아직 쓸 내용이 없는 섹션은 "작성 예정: <채워지는 시점>" 한 줄로 둠
- 갱신 시점: 이슈 PR마다 4·7번, 화면이 바뀌면 2번, 구조가 바뀌면 5·6번, 제출 전에 전체를 한 번 점검함
- 코드·작업 문서·사람의 답에서 확인한 사실만 씀. 8·9번의 판단(왜 이렇게 했는지, 무엇을 포기했는지)은 추정하지 않고 사람에게 물어 그 답으로 씀
- 명령과 경로는 실제와 맞는지 확인함(G6 조건). 구현하지 않은 것을 구현했다고 쓰지 않음

## 5. 게이트

| # | 게이트 | 위치 | 통과 조건 | 판정 | 실패 시 |
|---|---|---|---|---|---|
| 1 | G1 설계 | `plan` 전반 끝(이슈 분해 전) | 작업 이슈가 있음, 수용 기준마다 pass/fail 판정 가능, `questions.md` 열린 질문 0, `design.md`에 구조도·구성 요소 표·테스트 대체 지점, 결정마다 3가지 안과 사람의 선택, 수용 기준마다 담당 구성 요소가 있음, 규모 점검 통과(구성 요소마다 둔 이유, 넘기기만 하는 계층 없음) | 사람 | `req` 또는 설계 다시 |
| 2 | G2 계획 | `plan` 끝 | G1 통과, 수용 기준이 이슈에 연결, 이슈마다 테스트 목록, 크기 추정이 상한 이하, 이슈 순서와 의존이 적힘 | 사람 | 계획 다시(구조가 바뀌면 G1부터) |
| 3 | G4 Green | `tdd` 안 | 이슈 번호가 든 브랜치, 새 테스트가 먼저 의도한 이유로 실패(Red), 빌드 성공·경고 0(컴파일러·링커 경고는 빌드 설정으로 오류 처리, 예외 없음), 기대 테스트 번들마다 실행된 테스트 1개 이상, 전체 통과 | 자동 | 구현 수정, 같은 원인 3회 실패 시 사람 호출 |
| 4 | G6 PR | `pr` 끝 | CI 녹색, PR 5개 섹션(배경은 사람 답변), 작업해결 방법에 도식 또는 "도식 생략: 이유", PR과 이슈에 assignee·같은 라벨, 이슈 완료 기준 체크(남은 항목은 PR 본문에 이유), UI 변경이면 스크린샷, README 10개 섹션 유지와 명령·경로 일치, 크기 상한 이하, 사람 승인 | 자동+사람 | 수정 후 다시 |

### G4 명령(`scripts/verify.sh`)

```sh
#!/usr/bin/env bash
# G4 Green: 빌드 성공·경고 0, 기대 테스트 번들마다 실행된 테스트 1개 이상, 전체 테스트 통과.
# 단계마다 시간 제한을 두고 실패하면 바로 끝낸다. 시간 초과와 러너 멈춤은 종료 코드 124. 재시도는 호출자가 한다.
set -euo pipefail
cd "$(dirname "$0")/.."

SCHEME="${SCHEME:-<App>}"
DEST="${DEST:-platform=iOS Simulator,name=<기기>,OS=<OS>}"
EXPECTED_TEST_BUNDLES="${EXPECTED_TEST_BUNDLES:-${SCHEME}Tests}"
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

step "빌드"
# 증분 빌드는 이미 컴파일·링크된 결과의 경고를 다시 출력하지 않으므로, 컴파일러·링커 경고를 오류로 만들어 막는다.
# 로컬 SPM 패키지 target은 -suppress-warnings로 컴파일되어 -warnings-as-errors와 충돌하므로 억제를 끈다.
# 패키지 테스트 번들은 swiftc로 링크되어 -Wl, 형식을 받지 않으므로 -Xlinker로 넘긴다.
BUILD_STATUS=0
timeout "$BUILD_TIMEOUT" xcodebuild build-for-testing -scheme "$SCHEME" -destination "$DEST" \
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

# DEST의 id=가 있으면 그대로 쓰고, 없으면 name과 OS로 고른다. OS=latest나 OS 생략은 그 이름의 기기가 있는 가장 최신 iOS 런타임.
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
[ -n "$UDID" ] || fail "DEST에 맞는 시뮬레이터가 없음: $DEST"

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
```

- 경고 0: 증분 빌드는 이미 컴파일·링크된 결과의 경고를 로그에 다시 내지 않아 로그 검색만으로는 놓침. 컴파일러 경고는 `*_TREAT_WARNINGS_AS_ERRORS`, 링커 경고는 `-Xlinker -fatal_warnings`로 오류로 만들고, 로그 검색은 나머지 경고를 잡는 보조 장치로 둠. `ld: warning:`을 포함해 예외를 두지 않음. `appintentsmetadataprocessor`의 `] warning:` 줄은 도구 로그라 패턴에 걸리지 않음
- 로컬 SPM 패키지와 경고: Xcode는 로컬 패키지 target을 `-suppress-warnings`로 컴파일해 `SWIFT_TREAT_WARNINGS_AS_ERRORS=YES`가 넣는 `-warnings-as-errors`와 충돌함(`Conflicting options`). 그래서 `SWIFT_SUPPRESS_WARNINGS=NO`를 함께 넘김. `Package.swift`의 `treatAllWarnings`로는 풀리지 않음
- 링커 플래그 형식: 패키지 테스트 번들은 swiftc로 링크되어 `-Wl,-fatal_warnings`를 거부함(`unknown argument`). clang과 swiftc가 모두 받는 `-Xlinker -fatal_warnings`로 씀
- 기대 테스트 번들: 테스트가 0개여도 `test-without-building`은 성공으로 끝나고, 실행 수 합계만 보면 scheme에서 빠진 테스트 번들을 못 잡음. 결과 번들에서 `EXPECTED_TEST_BUNDLES`(쉼표나 공백으로 구분, 기본 `<App>Tests`)의 번들마다 실행된 테스트(전체 − 건너뜀)가 1개 이상인지 확인함. 번들을 읽지 못해도 실패로 끝남. 테스트 번들을 더하면 이 값과 CI `env`를 함께 고침
- 시간 제한과 즉시 종료: 빌드 600초, 부팅 180초, 테스트 300초(`BUILD_TIMEOUT`·`BOOT_TIMEOUT`·`TEST_TIMEOUT`으로 조정). 단계마다 소요 초를 출력하고, 실패하면 원인 줄과 로그 경로를 내고 바로 끝냄. 시간 초과와 러너 멈춤은 종료 코드 124. 빌드 로그 `ai/.last-build.log`, 테스트 로그 `ai/.last-test.log`(커밋하지 않음). 스크립트 안에서는 재시도하지 않음
- 기기 고르기와 미리 부팅: `DEST`에 `id=`가 있으면 그대로 쓰고, 없으면 `name`과 `OS`로 UDID를 고름. `OS=latest`나 `OS` 생략은 그 이름의 기기가 있는 가장 최신 iOS 런타임. 못 찾으면 바로 오류. 테스트 전에 `xcrun simctl bootstatus <udid> -b`로 부팅해 두어 부팅 시간과 러너 연결 시간을 나눠 봄. 테스트는 `-destination id=<udid> -parallel-testing-enabled NO`로 돌려 기기 복제본을 만들지 않음
- 확인 방법: 일부러 경고(쓰지 않는 변수, 중복 `-rpath`)를 앱 target과 패키지 target에 각각 넣고 같은 DerivedData로 두 번 빌드해 두 번 다 실패하는지 봄. `EXPECTED_TEST_BUNDLES`에 없는 번들 이름을 넣어 실패하는지 봄
- 단일 테스트: `xcodebuild test-without-building -scheme <App> -destination "$DEST" -only-testing:<App>Tests/<TestSuite>/<testFunction>()`(먼저 `build-for-testing` 필요)
- 린트·커버리지 하한은 도입하기로 정하면 이 스크립트에 추가(확인 필요)

### 로컬 SPM 패키지 테스트 등록

로컬 패키지의 test target을 scheme의 Testables에만 넣으면 빌드도 실행도 되지 않고 오류도 나지 않는다. 아래 둘이 모두 있어야 돈다.

- scheme(`<App>.xcscheme`)의 `BuildActionEntries`에 그 test target을 `buildForTesting = "YES"`로 넣음(`ReferencedContainer = "container:<패키지 경로>"`)
- `project.pbxproj` main group에 패키지 폴더 참조(`PBXFileReference`, `lastKnownFileType = wrapper`)가 있음
- 등록 뒤 `EXPECTED_TEST_BUNDLES`에 그 번들 이름을 더하고 verify 결과의 번들별 실행 수로 확인함

### 테스트 러너 멈춤

- 증상: `The test runner hung before establishing connection.`, 또는 로그에 `failed to bless service hub`, `unable to connect to "com.apple.instruments..."`. 원인은 시뮬레이터 서비스(CoreSimulator) 연결 실패였고, 스크립트를 바꿔도 풀리지 않음
- 처방(호출자 `verifier`·skill): ① `xcrun simctl shutdown all` ② CoreSimulator 서비스 재시작(`killall -9 com.apple.CoreSimulator.CoreSimulatorService`). 다른 세션의 시뮬레이터도 꺼지므로 사람 확인 뒤에 함 ③ `verify.sh`를 1회만 다시 실행 ④ 또 실패하면 `unverified`로 기록하고 CI 결과로 판정
- 같은 Mac에서 CI 러너와 로컬 테스트를 동시에 돌리면 자주 생김

### 기다리는 방법

- `verify.sh`는 백그라운드로 실행하고 완료 알림을 기다림
- `pgrep -f verify.sh` 같은 프로세스 폴링은 쓰지 않음. 폴링하는 셸의 명령 문자열에도 `verify.sh`가 들어 있어 자기 자신을 찾으므로 루프가 끝나지 않음
- 같은 검증을 겹쳐 돌리지 않음

### 스크린샷(`scripts/capture.sh`)

```sh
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
```

- 화면·레이아웃이 바뀐 PR만 찍음. 원하는 화면까지 이동하는 방법은 확인 필요(사람이 조작하거나 launch argument로 진입)
- `gh`로는 PR 본문에 이미지를 업로드할 수 없어(확인 필요) 스크린샷을 브랜치에 커밋하고 커밋 sha로 참조함: `![<화면>](https://github.com/<owner>/<repo>/blob/<sha>/ai/work/<id>/evidence/<화면>.png?raw=true)`. 브랜치 이름을 쓰면 squash 뒤 깨짐. 비공개 저장소 렌더링은 확인 필요

### PR 본문 5개 섹션(`.github/pull_request_template.md`)

각 섹션은 `## <제목>`과 작성 안내 주석(`<!-- -->`)으로 만듦. 1번 섹션에 `Closes #` 줄을 둠.

1. 작업내용: 한두 문장, `Closes #<id>`
2. 배경·결정 이유: 배경(사람 답변), 핵심 결정, 버린 대안과 이유(1~3개)
3. 작업해결 방법: 도식(4장 "도식"), 접근 방식, 읽는 순서, 리뷰어가 꼭 볼 곳
4. 결과물: 스크린샷(커밋 sha 링크), 없으면 "해당 없음: <이유>"
5. 테스트 실행 결과: 실행 명령, 통과/실패/건너뜀 수, CI 링크, `unverified` 항목, 체크하지 않은 완료 기준과 이유

### 이슈 완료 기준 체크(`pr` skill)

- `verifier`가 이슈 본문의 `- [ ] ` 항목마다 pass/fail/unverified와 근거(테스트 이름과 결과, CI 링크, 스크린샷 경로)를 돌려줌
- `pr`이 pass 항목만 `- [x]`로 바꿔 `gh issue edit <n> --body-file <파일>`로 올림. 바뀐 줄이 체크박스뿐인지 diff로 확인함
- 근거가 없거나 코드만 읽은 항목, `(수동)` 항목은 체크하지 않고 이유를 PR 본문에 적음. fail이면 `tdd`로 되돌림
- 판정 결과는 GitHub 이슈 체크와 PR 본문에만 둠. audit에 따로 적지 않음

### PR 생성·머지(`pr` skill 끝)

- 확인(이슈당 한 번): 결과 요약(PR 제목·본문, assignee·라벨, 체크리스트 결과, G6 자동 항목 판정, `unverified`)을 보여주고 "① 진행: rebase, audit 커밋, push, PR 생성, CI 녹색이면 squash 머지 ② 수정 요청"을 물음
- 진행: `main` 위로 rebase하고 audit 커밋을 맨 끝에 만든 뒤 push, `gh pr create --assignee @me --label <라벨>`(draft 아님, CI가 돌도록). CI 녹색이면 G6을 `GATE_RESULT`로 남기고 `gh pr merge <n> --squash`
- CI가 실패하거나 커밋을 더해야 하면 머지하지 않고 멈춰 사람에게 알림. 고친 뒤의 push는 다시 확인받음

### CI(`.github/workflows/ci.yml`)와 저장소 설정

```yaml
name: CI

on:
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]
  push:
    branches: [main]

jobs:
  verify:
    if: github.event_name != 'pull_request' || github.event.pull_request.draft == false
    runs-on: [self-hosted, macOS]
    timeout-minutes: 40
    steps:
      - uses: actions/checkout@v4
      - name: Build and test
        run: scripts/verify.sh
        env:
          SCHEME: <App>
          EXPECTED_TEST_BUNDLES: <App>Tests
```

- 러너: Xcode와 시뮬레이터가 설치된 Mac self-hosted 러너(`[self-hosted, macOS]` 라벨). 로컬 작업과 겹치지 않게 별도 Mac을 권장함. 러너의 Xcode·시뮬레이터 구성과 `DEST` 값은 확인 필요. GitHub 호스팅 macOS 러너를 쓰면 `runs-on`과 `DEST`를 그 이미지에 맞춤
- 공개 저장소에서 self-hosted 러너를 쓰면 fork PR이 러너에서 임의 코드를 돌릴 수 있음. 저장소 Actions 설정에서 외부 기여자의 fork PR 워크플로는 승인 뒤에만 돌게 둠
- 잡 이름 `verify`가 브랜치 보호의 필수 상태 검사 이름이 됨. draft PR은 건너뛰고 ready로 바뀔 때(`ready_for_review`) 돔
- 머지 방식: squash만 허용(merge commit·rebase merge 끔)
- `main` 브랜치 보호: PR 필수(승인 수 0, 새 push 시 기존 승인 무효), 머지 전 CI(`verify`) 통과와 브랜치 최신 필수, 선형 이력, 강제 push·삭제 금지, 관리자 포함. 비공개 저장소에서 쓸 수 있는지는 요금제에 따라 다름(확인 필요). 보호를 걸 수 없어도 규칙은 같음

## 6. Audit(AI 활용 기록)

저장소 전체에서 `ai/audit.md` 하나에 시간순으로 추가한다. 이슈별로 나누지 않는 이유는 작업이 이슈 여러 개에 걸칠 때(설계 변경, 이슈 재구성) 기록이 흩어지지 않고 한 곳에서 시간순으로 읽히게 하기 위해서다. 사람 프롬프트와 에이전트 응답 기록이 핵심이고, 나머지는 사람이 나중에 결정을 되짚을 때 필요한 것만 남긴다.

- 파일이 없으면 `# Audit Log`로 생성. 추가만 하고, 정정은 새 항목으로 추가
- 모든 항목에 `**Issue**: #<n>` 필드를 둠. 값은 `ai/current-work`의 이슈 번호이고, 없으면 `unassigned`. 항목 머리는 `## <제목>`, `**Timestamp**`(UTC), `**Issue**`, `**Event**` 순서
- 사람 입력은 `UserPromptSubmit` hook이 `HUMAN_INPUT`으로, 턴 마지막 응답은 `Stop` hook이 `AGENT_OUTPUT`으로 기록함. skill은 이 둘을 직접 쓰지 않음
- 두 hook 공통: `ai/audit.md` 끝에 추가하고 `ai/current-work` 값을 Issue 필드에 씀. 저장소 위치는 `CLAUDE_PROJECT_DIR`(없으면 스크립트 위치 기준). JSON은 `/usr/bin/python3`로 읽음. 실패해도 프롬프트·응답을 막지 않고 종료 코드 0
- `.claude/hooks/log-prompt.sh`: 표준 입력 JSON의 `prompt`를 읽고 `mask.py`로 가린 뒤 `HUMAN_INPUT`으로 추가함
- 사람이 아닌 입력은 기록하지 않음: 첫 줄(공백 제외)이 `<task-notification`(백그라운드 작업 알림), `<system-reminder`(시스템 알림), `<agent-message`(subagent 보고)로 시작하는 것. 여러 에이전트를 묶는 도구를 쓰면 그 도구가 넣는 작업 배정·에이전트 메일의 첫 줄 형식도 같은 방식으로 추가함
- `.claude/hooks/log-output.sh`: 표준 입력 JSON의 `last_assistant_message`를 읽고, 없으면 `transcript_path`에서 마지막 사용자 입력 뒤의 마지막 텍스트 응답을 찾음. `stop_hook_active`가 참이면 기록하지 않음. 빈 응답은 건너뛰고 `mask.py`로 가린 뒤 `AGENT_OUTPUT`으로 추가함(입력 JSON 필드 이름은 Claude Code 문서로 확인)
- `.claude/hooks/mask.py`(두 hook이 같이 씀): 임시 경로(`/tmp`, `/private/tmp`, `/var/folders`, `/private/var/folders` 아래)는 `<tmp>`, `$HOME`은 `~`, `/Users/<이름>`·`-Users-<이름>-`은 `<user>`, 토큰(`ghp_`·`gho_`·`ghu_`·`ghs_`·`ghr_`·`github_pat_`·`sk-` 뒤 20자 이상)과 `Bearer ` 뒤 값은 `***`. 토큰은 앞 글자가 영숫자·`_`·`-`가 아닐 때만 가려 `task-`, `risk-` 같은 일반 단어를 건드리지 않음
- 확인: 사람 프롬프트, 알림, 일반 단어(`task-id`, `risk-assessment`), 토큰 형태, 임시 경로를 샘플 입력으로 넣어 거르기·가림을 확인함. push 전에 audit에 가림이 빠진 값이 없는지 봄. push된 뒤에는 공개 이력에 남음
- `.claude/settings.json`: `$schema`(`https://json.schemastore.org/claude-code-settings.json`)와 `hooks`에 `UserPromptSubmit` → `"$CLAUDE_PROJECT_DIR"/.claude/hooks/log-prompt.sh`, `Stop` → `"$CLAUDE_PROJECT_DIR"/.claude/hooks/log-output.sh`를 각각 `{"hooks":[{"type":"command","command":"<경로>"}]}` 형식으로 등록함

```markdown
## Gate Result
**Timestamp**: 2026-01-01T09:30:00Z
**Issue**: #12
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: scripts/verify.sh 종료 0, 빌드 95초·부팅 4초·테스트 31초, <App>Tests 실행 42개 통과 42개, 경고 0

---
```

| # | Event | 누가·언제 | 필수 필드 |
|---|---|---|---|
| 1 | `HUMAN_INPUT` | hook, 사람 입력마다 | Issue, User Input(원문, 가림 처리) |
| 2 | `AGENT_OUTPUT` | hook, 턴이 끝날 때마다 | Issue, Agent Output(턴 마지막 응답, 가림 처리) |
| 3 | `DECISION_RECORDED` | skill, 결정 질문의 답이나 리뷰 지적 기각 | Issue, Decision, Options(3가지 안 요약), Rejected(버린 안과 이유), Input Ref(질문지 번호 `Q<n>`와 사람 답의 `HUMAN_INPUT` Timestamp) |
| 4 | `GATE_RESULT` | skill, G1·G2·G4·G6 판정 | Issue, Gate, Result(pass/fail/unverified), Evidence |

- 이슈 발행, 체크리스트, 승인은 GitHub 이슈·PR과 `HUMAN_INPUT`에 이미 남으므로 audit에 따로 적지 않음

## 7. 첫 실행 체크리스트

하네스 구성도 이슈를 먼저 발행하고 그 번호로 진행한다. 이 파일은 커밋한다. 빈 저장소면 첫 커밋에, 아니면 하네스 브랜치의 md 커밋에 담는다. 로컬 경로·계정 같은 저장소 밖 정보가 들어 있지 않은지 커밋 전에 확인한다.

| # | 할 일 | 완료 기준 |
|---|---|---|
| 1 | 저장소 설정: 4장 라벨 7개를 `gh label create <이름> --description "<설명>" --force`로 생성, 머지 방식을 squash만 허용, `gh auth status`로 계정 확인 | `gh label list`에 7개, merge commit·rebase merge 꺼짐 |
| 2 | 하네스 구성 이슈 발행(`--assignee @me --label harness`, 사람 확인 후). 이후 `<n>`은 이 이슈 번호 | 이슈 번호 확보 |
| 3 | `.gitignore`와 `.gitattributes`에 1.2절 항목을 넣음. `BOOTSTRAP.md`는 무시 목록에 넣지 않음 | `git status`에 `BOOTSTRAP.md`가 추적 대상으로 보임, `git check-attr merge ai/audit.md`가 `union` |
| 4 | 저장소에 커밋이 없으면 아래 "빈 저장소 첫 커밋"을 먼저 함. 그다음 `main` 최신에서 `chore/<n>-harness` 브랜치를 만들고 5~10번을 이 브랜치에서 진행. 커밋은 md → 기능별 | `main`에는 첫 커밋 하나뿐이거나 그대로 |
| 5 | Xcode 프로젝트 확인(없으면 앱 이름·최소 iOS·UI 프레임워크·테스트 프레임워크 질문). 테스트 타깃과 공유 scheme, 1.2절 `.editorconfig`와 Xcode 들여쓰기 설정 | `xcodebuild -list`로 scheme 확인, Swift 파일에 탭 문자 0건(`git grep -n "$(printf '\t')" -- '*.swift'`) |
| 6 | `scripts/verify.sh`·`capture.sh` 작성, 스모크 테스트 1개로 실행. 백그라운드로 돌리고 완료 알림을 기다림 | 로컬 G4 통과, 단계별 소요 초와 번들별 실행 수가 출력됨. 일부러 넣은 경고가 다시 빌드해도 실패. `EXPECTED_TEST_BUNDLES`에 없는 번들 이름을 넣으면 실패. 러너가 멈추면 5장 처방 뒤 1회만 다시 돌리고, 또 멈추면 `unverified`로 두고 CI로 판정 |
| 7 | 8장 대응 표대로 `CLAUDE.md`, `.claude/agents/` 7개, `.claude/skills/` 4개 생성 | 표의 모든 행이 대상 파일에 들어감 |
| 8 | hook 3개와 `.claude/settings.json`, `ai/current-work`에 `<n>` | 프롬프트 1개에 `ai/audit.md`의 `HUMAN_INPUT`, 턴 끝에 `AGENT_OUTPUT`이 생기고 두 항목 모두 `**Issue**: #<n>`. `ai/current-work`를 지우면 `unassigned`. 6장 샘플로 거르기·가림 확인 |
| 9 | `.github/workflows/ci.yml`, PR 템플릿(5개 섹션) | 하네스 PR에서 CI 녹색 |
| 10 | `doc-writer`로 README 뼈대(10개 섹션 제목, 내용 없는 섹션은 "작성 예정") | 섹션 제목·순서가 4장 "README 구성"과 같고 명령·경로가 실제와 일치 |
| 11 | `/pr`로 audit 커밋, push, PR(`Closes #<n>`, `--label harness`), CI 확인, squash 머지(사람 확인 한 번) | CI 녹색, `main`에 PR 머지로 들어감 |
| 12 | 머지 뒤 `main` 브랜치 보호를 켬(5장 CI 절) | 직접 push가 거절됨(걸 수 없으면 이유를 audit에) |
| 13 | 삭제 이슈를 발행하고(`docs` 라벨) 브랜치에서 `BOOTSTRAP.md`를 지워 PR로 머지. 지우기 전에 8장 표의 모든 행이 옮겨졌는지 확인 | `git grep -n BOOTSTRAP -- ':!BOOTSTRAP.md'` 0건, `main`에 `BOOTSTRAP.md` 없음 |
| 14 | 첫 작업 이슈를 발행하고 `/req`로 시작 | 자료가 `ai/inputs/`에 저장됨 |

### 빈 저장소 첫 커밋

커밋이 하나도 없는 저장소에는 PR의 기준이 될 `main`이 없다. 이때만 `main`에 직접 커밋한다.

- 확인: `git rev-parse --verify HEAD`가 실패하고 원격에도 브랜치가 없을 때(`git ls-remote --heads origin` 결과 없음)만 해당함. 커밋이 하나라도 있으면 이 절을 쓰지 않음
- 내용: `.gitignore`(1.2절 항목), README 뼈대(10개 섹션 제목), `BOOTSTRAP.md`만 담음. 하네스 파일, 프로젝트 파일, 소스는 넣지 않고 브랜치에서 PR로 올림
- 커밋: `main`에 `chore: 저장소 초기화 (#<n>)` 하나. `<n>`은 하네스 구성 이슈 번호
- push: 사람 확인 뒤 `git push -u origin main`. 강제 push는 하지 않음
- 이후: 두 번째 커밋부터는 예외 없이 브랜치와 PR로 진행함. 브랜치 보호는 하네스 PR 머지 뒤에 켜므로(12번) 첫 커밋의 push는 막히지 않음
- hook이 아직 없어 이 커밋의 프롬프트는 자동으로 기록되지 않음. 하네스 PR의 audit 첫 항목에 "빈 저장소 첫 커밋: <sha>, 담은 파일"을 `DECISION_RECORDED`로 남김

### 구축 중 주의

- 테스트 러너 멈춤: 원인은 대개 CoreSimulator 서비스 연결 실패(`failed to bless service hub`)임. `simctl shutdown all`과 서비스 재시작(사람 확인) 뒤 1회만 다시 돌리고, 또 멈추면 `unverified`로 두고 CI로 판정함(5장)
- 캐시 빌드 경고 누락: 경고를 오류로 만드는 빌드 설정을 먼저 넣음(5장)
- 로컬 SPM 패키지: `SWIFT_SUPPRESS_WARNINGS=NO`와 `-Xlinker -fatal_warnings`가 없으면 빌드가 옵션 충돌이나 `unknown argument`로 실패함. 패키지 test target은 scheme `BuildActionEntries`와 pbxproj 폴더 참조까지 있어야 돌고, 빠지면 오류 없이 건너뜀(5장)
- 테스트 0개 통과: 합계가 아니라 기대 번들마다 실행 수를 확인함(`EXPECTED_TEST_BUNDLES`, 5장)
- 검증 대기: 백그라운드 실행 뒤 완료 알림을 기다림. `pgrep -f verify.sh` 폴링은 자기 자신을 찾아 끝나지 않음. 같은 검증을 겹쳐 돌리지 않음
- hook 기록 오염: 알림·subagent 보고가 사람 입력으로 기록되지 않는지, 임시 경로가 가려지는지 샘플로 확인한 뒤 첫 커밋을 함
- 과설계: 화면 몇 개짜리 앱에 계층·protocol·이슈를 늘리면 PR마다 절차가 반복돼 일정이 밀림. G1에서 규모 점검을 하고 가장 단순한 안을 추천함
- 범위 밖 하네스 수정: 작업 중 `scripts/`·CI를 고쳐야 하면 그 자리에서 사람에게 묻고, 기본은 별도 `harness` 이슈(4장 "워크플로우")
- 동시 세션: 세션마다 워크트리를 나눔

## 8. 생성 파일 대응 표

이 파일이 지워져도 규칙이 남도록 아래처럼 옮긴다. "N장" 같은 이 파일 기준 참조는 대상 파일 경로나 내용으로 바꾼다.

| # | 이 파일의 내용 | 옮길 곳 |
|---|---|---|
| 1 | 1.1 원칙 | `CLAUDE.md` "원칙"과 "코딩 규칙", 3가지 안 규칙은 `req`·`plan` SKILL.md와 `planner.md`에도, 들여쓰기·문서 주석은 `developer.md`에도, 문서 주석 점검은 `reviewer.md`에도 |
| 2 | 1.2 디렉터리 구조, `.gitignore`, `.gitattributes`, `.editorconfig`·Xcode 들여쓰기 설정, 폴더 동기화 그룹 | `CLAUDE.md` "구조"와 "명령", `.gitignore`, `.gitattributes`, `.editorconfig`, `<App>.xcodeproj/project.pbxproj` |
| 3 | 5장 실행 명령, 단일 테스트 명령, 시간 제한·로그, 로컬 SPM 패키지 경고·등록, 러너 멈춤 처방, 기다리는 방법 | `CLAUDE.md` "명령", 처방은 `verifier.md`와 `tdd`·`pr` SKILL.md(서비스 재시작 사람 확인), 기다리는 방법은 `tdd`·`pr` SKILL.md |
| 4 | 2장 skill 표와 뼈대 | `.claude/skills/<name>/SKILL.md` 4개 |
| 5 | 3장 subagent 표와 규칙 | `.claude/agents/<name>.md` 7개 |
| 6 | 4장 워크플로우, 범위 밖 하네스 변경, 작업 자료 받기, 질문지, 아키텍처 설계, 이슈·PR 단위(이슈 본문 작성 원칙, 이슈·PR 접기), Assignee·라벨 | `CLAUDE.md` "워크플로우"와 "질문지", 자료 받기는 `req`, 질문지 규칙은 `req`·`plan` SKILL.md와 `planner.md`, 설계·이슈 본문·이슈 발행은 `plan` SKILL.md와 `planner.md`, 범위 밖 하네스 변경은 `tdd` SKILL.md에도 |
| 7 | 4장 커밋 규칙, audit 커밋(`ai/audit.md` 하나, rebase 충돌 처리) | `CLAUDE.md` "커밋·PR 규칙", `developer.md`, `tdd`·`pr` SKILL.md |
| 8 | 4장 PR 작성 원칙, 도식, 5장 PR 본문 5개 섹션 | `.github/pull_request_template.md`, `pr-writer.md`, `pr` SKILL.md, README 도식은 `doc-writer.md`, `CLAUDE.md` "커밋·PR 규칙" 요약 |
| 9 | 4장 README 구성(10개 섹션 표와 갱신 규칙) | `doc-writer.md`, 갱신 시점은 `pr` SKILL.md |
| 10 | 5장 게이트 표 | `CLAUDE.md` "게이트", G1·G2는 `plan`, G4는 `tdd`, G6은 `pr` SKILL.md |
| 11 | 5장 `verify.sh`·`capture.sh`, CI와 저장소 설정 | `scripts/`, `.github/workflows/ci.yml`, 저장소 설정, 보호 규칙은 `CLAUDE.md` "워크플로우" |
| 12 | 5장 이슈 완료 기준 체크, PR 생성·머지 | `pr` SKILL.md, 판정 기준은 `verifier.md` |
| 13 | 6장 audit 규칙(`ai/audit.md` 하나, Issue 필드)·이벤트 표, hook 동작 | `CLAUDE.md` "Audit", `.claude/hooks/`, `.claude/settings.json`, README 8번 기록 위치는 `doc-writer.md` |
| 14 | "확인 필요"로 남은 값 | `CLAUDE.md` "미정 사항" |
| 15 | 머리말, 7장 체크리스트, 이 표 | 옮기지 않음 |
