# GithubSearch

## 1. 소개

- GitHub 저장소를 검색하고 결과를 앱 안 WebView로 여는 iOS 앱
- 최근 검색어를 기기에 저장해 다시 검색하고 자동완성에 씀
- SwiftUI, 최소 iOS 18, Swift Testing, 외부 의존성 없음(GitHub REST API 직접 호출)

## 2. 데모

<img src="ai/work/53/media/flow-search.gif" width="300" alt="최근 검색어로 검색하고 저장소를 연 뒤 돌아오는 흐름">

- 흐름: 검색창 탭 → 최근 검색어 선택 → 결과 스크롤 → 저장소 열기 → 뒤로
- 원본 영상: [flow-search.mov](ai/work/53/media/flow-search.mov)

## 3. 화면

| 검색 홈(기록 없음) | 검색 홈(최근 검색어) | 검색창 포커스 | 자동완성 |
|---|---|---|---|
| <img src="ai/work/53/evidence/01-search-empty.png" width="180"> | <img src="ai/work/53/evidence/02-recent.png" width="180"> | <img src="ai/work/53/evidence/03-search-focused.png" width="180"> | <img src="ai/work/53/evidence/04-autocomplete.png" width="180"> |

| 전체삭제 확인 | 검색 중 | 검색 결과 | 결과 없음 |
|---|---|---|---|
| <img src="ai/work/53/evidence/10-delete-all-confirm.png" width="180"> | <img src="ai/work/53/evidence/05-results-loading.png" width="180"> | <img src="ai/work/53/evidence/06-results.png" width="180"> | <img src="ai/work/53/evidence/09-no-results.png" width="180"> |

| 연결 오류 | 요청 한도 초과 | 저장소 열기 | 저장소 페이지 |
|---|---|---|---|
| <img src="ai/work/53/evidence/11-search-error.png" width="180"> | <img src="ai/work/53/evidence/12-rate-limited.png" width="180"> | <img src="ai/work/53/evidence/07-webview-loading.png" width="180"> | <img src="ai/work/53/evidence/08-webview.png" width="180"> |

## 4. User Flow

![User Flow](ai/work/53/media/user-flow.png)

- 원본: [user-flow.html](ai/work/53/user-flow.html), 생성 스크립트 [user_flow.py](ai/work/53/user_flow.py)

## 5. 주요 기능

| # | 기능 | 상태 |
|---|---|---|
| 1 | 최근 검색어: 최신순 최대 10개, 대소문자 무시 중복 제거, 개별·전체 삭제, 앱 재시작 후 유지 | 완료 |
| 2 | 자동완성: 입력으로 시작하는 최근 검색어를 날짜와 함께 제안 | 완료 |
| 3 | 저장소 검색: 결과 수, 썸네일·이름·소유자 목록, 한 화면 안에서 재검색 | 완료 |
| 4 | 다음 페이지 미리 불러오기: 끝에서 5개 전에 요청, 최대 1,000개 | 완료 |
| 5 | 상태 화면: 로딩 스켈레톤, 결과 없음, 연결 오류·요청 한도 초과 안내와 다시 시도 | 완료 |
| 6 | 저장소 WebView: 로딩 진행 막대, 실패 안내와 다시 시도, 뒤로 가면 목록 위치 유지 | 완료 |
| 7 | 썸네일 메모리 캐시(LRU), 다운샘플링 | 완료 |
| 8 | 다크 모드, 대비 4.5:1 이상, 터치 영역 44pt, VoiceOver | 완료 |

기능별 세부 규칙과 이슈는 [요구사항](ai/work/5/requirements.md)과 [DEVELOPMENT.md](DEVELOPMENT.md).

## 6. 실행 방법

- Xcode 27, iOS 18 이상 시뮬레이터

```sh
git clone https://github.com/MOON-HJ/GithubSearch.git
cd GithubSearch
open GithubSearch.xcodeproj
```

- 빌드·테스트: `scripts/verify.sh`

## 7. 문서

| # | 문서 | 내용 |
|---|---|---|
| 1 | [DEVELOPMENT.md](DEVELOPMENT.md) | 아키텍처, 기술 결정, 테스트와 검증, AI 활용 개발, 트레이드오프와 한계 |
| 2 | [요구사항](ai/work/5/requirements.md)·[설계](ai/work/5/design.md) | 수용 기준, 구조와 결정 기록 |
| 3 | [CLAUDE.md](CLAUDE.md) | AI 에이전트 작업 규칙(하네스) |
| 4 | [ai/audit.md](ai/audit.md), [Audit Viewer](https://moon-hj.github.io/GithubSearch/) | AI 활용 기록과 타임라인 |
| 5 | [ai/transcripts/](ai/transcripts/README.md) | Claude Code 대화 기록(가림 처리) |
| 6 | `ai/work/<이슈번호>/` | 이슈별 질문지·계획·스크린샷 |
