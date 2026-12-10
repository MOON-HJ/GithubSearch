# 계획: GitHub 저장소 검색 앱 (#5)

- 근거: `requirements.md`, `design.md`(G1 승인), `questions.md` Q5(기본 → 다음 페이지 → 자동완성)
- 기한: 2026-12-12 09:00. 기본 요구사항 이슈(1~6)를 먼저 머지하고, 남는 시간에 7 → 8 순서로 진행함
- 이슈 번호: I1 #6, I2 #7, I3 #8, I4 #9, I5 #10, I6 #11, I7 #12, I8 #13(2026-12-10 발행)
- 크기 추정은 생성 파일(`*.pbxproj`, `*.xcscheme`), `ai/work/**`, `ai/audit.md`를 뺀 변경 줄 수

## 이슈 순서와 의존

```mermaid
flowchart LR
  I1[I1 패키지 골격·테스트 등록] --> I2[I2 최근 검색어 도메인·저장]
  I1 --> I4[I4 저장소 검색 API]
  I2 --> I3[I3 검색 화면]
  I4 --> I5[I5 검색 결과 화면]
  I3 --> I5
  I5 --> I6[I6 저장소 WebView]
  I5 --> I7[I7 다음 페이지]
  I3 --> I8[I8 자동완성]
```

- 진행 순서: I1 → I2 → I3 → I4 → I5 → I6 → I7 → I8
- I2와 I4는 서로 의존하지 않음. 같은 시간에 한 사람이 하므로 순서대로 진행함
- md 문서(`requirements.md`, `questions.md`, `design.md`, `plan.md`)는 I1 브랜치의 첫 커밋으로 올림

## 이슈 목록

| # | 이슈 | 제목 | 라벨 | 브랜치 접두사 | 수용 기준 | 예상 규모 |
|---|---|---|---|---|---|
| I1 | #6 | chore: GithubSearchKit 패키지 골격과 테스트 등록 | `harness` | `chore/` | (기반) | 약 150줄, 파일 14개 |
| I2 | #7 | feat: 최근 검색어 저장과 관리 규칙 | `feature` | `feat/` | S2~S7, S10 | 약 250줄, 파일 7개 |
| I3 | #8 | feat: 검색 화면과 최근 검색어 목록 | `feature` | `feat/` | S1, S5, S6, S8, S9(경로·기록), S10 | 약 300줄, 파일 7개 |
| I4 | #9 | feat: GitHub 저장소 검색 API 연결 | `feature` | `feat/` | R2(데이터), R3(데이터), R6(오류 변환) | 약 300줄, 파일 9개 |
| I5 | #10 | feat: 검색 결과 화면 | `feature` | `feat/` | R1, R2, R3, R5, R6, S9(결과 표시) | 약 350줄, 파일 8개 |
| I6 | #11 | feat: 저장소 WebView | `feature` | `feat/` | R4 | 약 120줄, 파일 4개 |
| I7 | #12 | feat: 다음 페이지 미리 불러오기 | `feature` | `feat/` | X3, X4 | 약 200줄, 파일 6개 |
| I8 | #13 | feat: 최근 검색어 기반 자동완성 | `feature` | `feat/` | X1, X2 | 약 200줄, 파일 6개 |

## 이슈별 내용과 테스트

### I1. chore: GithubSearchKit 패키지 골격과 테스트 등록
- 무엇: `Packages/GithubSearchKit/Package.swift`(target 5개, 테스트 target 4개), 모듈마다 빈 진입 파일과 스모크 테스트, 앱 타깃의 로컬 패키지 참조와 product 의존, scheme `BuildActionEntries`에 테스트 target 4개 등록, `EXPECTED_TEST_BUNDLES`(`scripts/verify.sh` 기본값, `ci.yml` `env`) 갱신, `CLAUDE.md` 구조·명령 갱신
- 완료 기준
  - `scripts/verify.sh`가 번들 5개 각각 1개 이상 실행하고 통과
  - 패키지 target에 일부러 넣은 경고로 빌드가 실패(로컬 패키지 경고 억제가 꺼져 있는지)
  - `Domain` 모듈이 SwiftUI·UIKit·Foundation 네트워크·UserDefaults를 import하지 않음(`grep` 확인)
- 테스트: 모듈별 스모크 테스트 1개씩(`DomainTests`, `DataTests`, `SearchFeatureTests`, `SearchResultFeatureTests`)
- 정리: 모듈 표지 파일(`<모듈>Module.swift`)과 스모크 테스트는 골격용임. 그 모듈에 실제 코드와 테스트가 들어오는 이슈(I2~I5)에서 함께 지움

### I2. feat: 최근 검색어 저장과 관리 규칙
- 무엇: `DomainImpl` target 추가(D7, 앱 타깃 product 의존 포함), `Domain`의 `RecentSearch`, `RecentSearchRepository`, `RecentSearchUseCase` protocol, `DomainImpl`의 `DefaultRecentSearchUseCase`, `Data`의 `UserDefaultsRecentSearchRepository`
- 테스트(`DomainTests`)
  - 기록하면 맨 위에 오고 검색 시각이 저장됨
  - 같은 검색어(앞뒤 공백, 대소문자만 다름)를 다시 기록하면 하나만 남고 맨 위로 가며 표시는 마지막 입력 형태
  - 11개째를 기록하면 가장 오래된 항목이 빠지고 10개 유지
  - 목록이 검색 시각 최신순
  - 개별 삭제는 그 항목만, 전체 삭제는 모두 지움
  - 공백뿐인 검색어는 기록하지 않음
- 테스트(`DataTests`)
  - 저장한 목록을 새 저장소 인스턴스로 읽으면 같은 순서와 값(임시 `UserDefaults` 도메인)
  - 저장된 값이 깨졌으면 빈 목록을 돌려줌

### I3. feat: 검색 화면과 최근 검색어 목록
- 무엇: `SearchFeature`의 `SearchPresenter`, `SearchView`, `SearchRoute`, `DesignSystem`의 `DesignTokens`, 앱 `AppContainer` 조립. 결과 화면 자리는 I5 전까지 검색어만 보여주는 임시 화면
- 테스트(`SearchFeatureTests`, 가짜 `RecentSearchUseCase`)
  - 시작할 때 최근 검색어 목록을 읽음
  - search 실행 시 검색어를 기록하고 `SearchRoute.results(검색어)`를 경로에 추가
  - 공백뿐이면 기록·이동하지 않음
  - 최근 검색어 선택 시 기록 갱신과 결과 경로 추가
  - 개별·전체 삭제 후 목록 갱신
- 수동 확인: 최근 검색어 목록, 삭제 버튼, 전체 삭제, 앱 재실행 후 유지(스크린샷)

### I4. feat: GitHub 저장소 검색 API 연결
- 무엇: `Domain`의 `GitHubRepo`, `RepoSearchPage`, `RepoSearchError`, `RepoSearchRepository`, `SearchReposUseCase` protocol, `DomainImpl`의 `DefaultSearchReposUseCase`(첫 페이지), `Data`의 `GitHubRepoSearchRepository`, `RepoSearchResponseDTO`
- 테스트(`DataTests`, `URLProtocol` 스텁)
  - 요청 URL이 `https://api.github.com/search/repositories?q={검색어}&page={페이지}`이고 검색어가 인코딩됨
  - 응답 JSON에서 `total_count`, `name`, `owner.login`, `owner.avatar_url`, `html_url`을 Entity로 변환
  - 403·429는 `RepoSearchError.rateLimited`, 연결 실패는 `.network`, 디코딩 실패는 `.decoding`
- 테스트(`DomainTests`, 가짜 Repository)
  - 첫 검색은 1페이지를 요청하고 결과와 전체 개수를 돌려줌

### I5. feat: 검색 결과 화면
- 무엇: `SearchResultFeature`의 `SearchResultPresenter`, `SearchResultView`, `RepoRow`, `RepoThumbnail`, `AppContainer`에서 I3의 임시 화면을 교체
- 테스트(`SearchResultFeatureTests`, 가짜 `SearchReposUseCase`)
  - 화면이 뜨면 불러오는 중 → 결과 있음, 전체 개수 문자열이 "266,714개 저장소" 형식
  - 결과 0건이면 결과 없음 상태
  - 요청 제한이면 제한 안내 오류, 그 밖의 실패는 일반 오류, 다시 시도하면 다시 요청
- 수동 확인: 목록 행(썸네일·이름·소유자), 결과 수, 결과 없음, 오류 화면(스크린샷)

### I6. feat: 저장소 WebView
- 무엇: `SearchResultFeature`의 `RepoWebView`(WKWebView), 행 선택 시 `navigationDestination(item:)`으로 이동
- 테스트(`SearchResultFeatureTests`)
  - 행을 선택하면 Presenter의 선택된 저장소가 그 저장소가 됨
- 수동 확인: 저장소 페이지가 열리고 뒤로 가면 결과 목록 위치가 유지됨(스크린샷)

### I7. feat: 다음 페이지 미리 불러오기
- 무엇: `SearchReposUseCase` 다음 페이지와 유무 판정, `SearchResultPresenter` 요청 시점(끝에서 5개 전 행이 보이면), 목록 끝 로딩 표시
- 테스트(`DomainTests`)
  - 다음 페이지 요청 시 페이지 번호가 1 늘고 결과가 이어 붙음
  - 불러온 개수가 `min(전체 개수, 1000)`에 이르면 더 요청하지 않음
- 테스트(`SearchResultFeatureTests`)
  - 끝에서 5개 전 행이 보이면 한 번만 요청(불러오는 중 중복 요청 없음)
  - 다음 페이지를 불러오는 동안 로딩 표시 상태
  - 다음 페이지 실패 시 이미 받은 결과는 유지
- 수동 확인: 스크롤 시 끊김 없이 이어짐, 로딩 표시(스크린샷)

### I8. feat: 최근 검색어 기반 자동완성
- 무엇: `RecentSearchUseCase` 접두어 제안, `SearchPresenter` 입력값에 따른 제안 목록, `SearchView` 자동완성 행(검색어와 `MM. dd.` 날짜)
- 테스트(`DomainTests`)
  - 입력값으로 시작하는 최근 검색어만 최신순으로 제안(대소문자 무시)
- 테스트(`SearchFeatureTests`)
  - 입력값이 바뀌면 제안 목록이 바뀌고, 비우면 최근 검색어 목록으로 돌아감
  - 제안 선택 시 검색 실행과 같은 동작
  - 날짜 문자열이 `MM. dd.` 형식(고정 시각)
- 수동 확인: 입력 중 자동완성과 날짜 표시(스크린샷)

## 상위 이슈 연결

- 상위 이슈 #5 본문에 task list로 I1~I8을 추가하고, 하위 이슈 본문 맨 위에 `상위: #5`와 선행 이슈를 적음
