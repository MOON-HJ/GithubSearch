# 질문지: 49

상태: resolved

## Q1. Viewer는 audit 원본을 어디서 읽나요?
- 맥락: "audit이 바뀌면 별도 빌드 없이 최신 기록 반영"이 요구사항임. `raw.githubusercontent.com`의 `main/ai/audit.md`는 CORS를 허용하고(`access-control-allow-origin: *`) 5분 캐시(`max-age=300`)가 있음. GitHub Contents API는 인증 없이 시간당 60회 제한
- 기다리는 작업: 로더 구현
- 선택지:
  - [x] A안: 기본은 `raw.githubusercontent.com/MOON-HJ/GithubSearch/main/ai/audit.md`를 실행할 때 `fetch`함. `?src=<경로>`로 다른 위치(로컬 서버의 `ai/audit.md`, 다른 브랜치)를 지정 가능 **(추천)**
    - 이점: `main` 머지만으로 최신 반영(최대 5분), Pages 재배포 불필요, 로컬 확인도 가능 / 한계점: GitHub raw 서버 가용성에 기댐, 5분까지 늦을 수 있음 / 영향도 중
  - [ ] B안: Pages 배포 때 `ai/audit.md`를 사이트에 복사하고 상대 경로로 읽음
    - 이점: 같은 출처라 외부 의존 없음 / 한계점: audit이 바뀔 때마다 배포가 다시 돌아야 해 "별도 빌드 없이"와 어긋남 / 영향도 중
  - [ ] C안: GitHub Contents API로 읽음
    - 이점: 커밋 sha 등 메타데이터도 받음 / 한계점: 인증 없이 시간당 60회 제한, base64 디코딩 필요 / 영향도 중
  - [ ] 기타:
- 추천 이유: 요구사항(재빌드 없이 최신 반영)을 가장 단순하게 충족
- 답변: A
- 반영 결과: docs/audit-viewer.js 로더가 raw main 기본, ?src= 지정

## Q2. GitHub Pages는 어떻게 배포하나요?
- 맥락: Pages는 아직 설정되지 않음. CI는 self-hosted macOS 러너에서 `verify.sh`만 돌림. Pages 설정 변경은 저장소 설정을 바꾸는 외부 동작이라 실행 전 확인을 받음
- 기다리는 작업: Viewer 파일 위치, Pages 설정
- 선택지:
  - [x] A안: "Deploy from a branch"로 `main`의 `/docs` 폴더를 배포. Viewer는 `docs/index.html`·`docs/audit-viewer.js`·`docs/audit-viewer.css`, Jekyll 처리를 끄는 `docs/.nojekyll` **(추천)**
    - 이점: 워크플로 추가 없음, `main` 머지 시 GitHub가 자동 배포, 주소가 `https://moon-hj.github.io/GithubSearch/` / 한계점: `docs/` 폴더가 Pages 전용이 됨 / 영향도 중
  - [ ] B안: GitHub Actions 워크플로(`actions/deploy-pages`)로 `tools/audit-viewer/`를 배포
    - 이점: 배포 대상 폴더를 자유롭게 정함 / 한계점: CI 파일이 늘고 Viewer 변경 때마다 워크플로가 돎 / 영향도 중
  - [ ] C안: `gh-pages` 브랜치에 Viewer만 둠
    - 이점: `main`과 분리 / 한계점: 브랜치가 둘이라 Viewer 변경이 PR·리뷰 흐름(main 보호)을 거치지 않음 / 영향도 중
  - [ ] 기타:
- 추천 이유: 설정 한 번으로 끝나고 Viewer 변경도 일반 PR로 리뷰됨
- 답변: A
- 반영 결과: docs/ 폴더에 Viewer, Pages 브랜치 배포(main /docs) 설정은 실행 전 확인

## Q3. 파서 테스트는 어떻게 하나요?
- 맥락: 이 Mac에 Node 22가 있음. 저장소에는 JS 도구·`package.json`이 없음. CI는 iOS `verify.sh`만 돌림
- 기다리는 작업: 파서 TDD, CI
- 선택지:
  - [x] A안: 파서를 ES module(`docs/audit-parser.js`)로 분리해 브라우저와 Node가 같이 쓰고, Node 내장 `node --test`로 테스트(`docs/tests/`). `package.json`·의존성 없음. CI `verify` 잡에 `node --test` 단계 추가 **(추천)**
    - 이점: 의존성 0, 같은 코드를 테스트, CI에서 회귀 검사 / 한계점: self-hosted 러너에 Node가 있어야 함(확인 필요) / 영향도 중
  - [ ] B안: A안과 같지만 CI에는 넣지 않고 로컬에서만 실행
    - 이점: CI 변경 없음 / 한계점: 회귀를 PR에서 못 잡음 / 영향도 하
  - [ ] C안: 단위 테스트 없이 샘플 audit으로 브라우저 수동 확인
    - 이점: 가장 빠름 / 한계점: TDD 원칙과 맞지 않음 / 영향도 중
  - [ ] 기타:
- 추천 이유: 파서가 Viewer의 핵심이고 audit 형식이 바뀌면 깨지기 쉬움
- 답변: A
- 반영 결과: docs/audit-parser.js + docs/tests/*.test.mjs, node --test, CI 단계 추가

## Q4. 상세 내용(여러 줄 값)은 어떻게 표시하나요?
- 맥락: `HUMAN_INPUT`의 `User Input`, `Evidence` 등은 여러 줄 Markdown(목록, 코드 스팬, 코드 블록)임. audit에는 외부 입력이 그대로 들어가므로 HTML을 그대로 넣으면 스크립트 주입 위험이 있음
- 기다리는 작업: 상세 패널 렌더링
- 선택지:
  - [x] A안: 모든 값을 텍스트로 넣고(`textContent`) 줄바꿈만 유지(`white-space: pre-wrap`) **(추천)**
    - 이점: 주입 위험 0, 구현 단순 / 한계점: Markdown 강조·목록이 원문 기호로 보임 / 영향도 하
  - [ ] B안: 코드 스팬·코드 블록·목록만 직접 변환(먼저 이스케이프)
    - 이점: 읽기 좋음 / 한계점: 변환기 코드·테스트가 늘어남 / 영향도 중
  - [ ] C안: CDN Markdown 라이브러리(`marked`)와 sanitizer(`DOMPurify`)
    - 이점: 완전한 Markdown / 한계점: 외부 스크립트 의존, 공급망 위험 / 영향도 중
  - [ ] 기타:
- 추천 이유: 감사 기록은 원문 그대로가 정확하고 안전함
- 답변: A
- 반영 결과: textContent + white-space: pre-wrap

## Q5. 크기 상한 초과(538줄)
- 맥락: 파서·테스트·CI 약 210줄, Viewer 화면(HTML·CSS·JS)과 문서 약 330줄로 합계가 상한 400줄을 넘음
- 기다리는 작업: 커밋·PR
- A안: 이슈를 나눔(파서·CI / 화면·Pages). 규칙을 지키지만 PR이 2개가 됨. 영향도 중
- B안: #49 한 PR로 예외. HTML·CSS가 대부분이라 읽기 부담이 적음. 규칙 예외가 남음. 영향도 하
- C안: CSS를 줄여 맞춤. 다크 모드·모바일 품질이 떨어질 수 있음. 영향도 중
- 추천: A안(CLAUDE.md 크기 규칙)
- 답변: B안
- 반영 결과: 한 PR로 올리고 본문 "테스트 실행 결과"에 상한 초과와 이유를 적음
