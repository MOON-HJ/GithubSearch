# GithubSearch

## 1. 개요

GitHub 저장소 검색 iOS 앱. 검색어를 입력하면 GitHub 검색 API로 저장소를 찾아 목록으로 보여주고, 최근 검색어를 기기에 저장해 다시 쓸 수 있게 함. 기술 스택은 SwiftUI, 최소 iOS 18, Swift Testing. 요구사항은 [`ai/work/5/requirements.md`](ai/work/5/requirements.md).

## 2. 데모

| 검색 화면 | 자동완성 | 검색 결과 | 결과 없음 | 저장소 페이지 | 다음 페이지 로딩 | 포커스 중 자동완성 | 제자리 재검색 |
|---|---|---|---|---|---|---|---|
| <img src="ai/work/8/evidence/search-recent.png" width="240"> | <img src="ai/work/13/evidence/autocomplete.png" width="240"> | <img src="ai/work/10/evidence/result-list.png" width="240"> | <img src="ai/work/10/evidence/result-empty.png" width="240"> | <img src="ai/work/11/evidence/repo-webview.png" width="240"> | <img src="ai/work/12/evidence/next-page-loading.png" width="240"> | <img src="ai/work/25/evidence/focus-autocomplete.png" width="240"> | <img src="ai/work/25/evidence/research-in-place.png" width="240"> |

## 3. 요구 환경과 실행 방법

- Xcode 27, iOS 18 이상 시뮬레이터

```sh
git clone https://github.com/MOON-HJ/GithubSearch.git
cd GithubSearch
open GithubSearch.xcodeproj
```

## 4. 구현 기능

| # | 기능 | 상태 |
|---|---|---|
| 1 | 최근 검색어 규칙: 앞뒤 공백 제거, 대소문자 무시 중복 제거(표시는 마지막 입력 형태), 최신순, 최대 10개, 개별·전체 삭제, 공백 검색어 무시 | 완료(#7, #8) |
| 2 | 최근 검색어 기기 저장(UserDefaults, 앱 재시작 후 유지) | 완료(#7, #8) |
| 3 | 검색 화면: 제목 아래 커스텀 검색바, 키보드 search로 검색, 최근 검색어 표시·선택(행 전체)·삭제·전체삭제(시스템 확인 팝업), 검색어를 지워도 입력 포커스 유지 | 완료(#8, #22) |
| 4 | GitHub 저장소 검색 API 연결(첫 페이지), 403·429 요청 제한·연결 문제(오프라인·timeout 등)·그 밖의 연결 실패·응답 해석 실패를 오류로 구분, 요청 timeout 15초 | 완료(#9, #28) |
| 5 | 검색 결과 화면: 결과 수(천 단위 구분), 썸네일·이름·소유자 목록, 결과 없음, 요청 제한·연결 문제·일반 오류 안내와 다시 시도. 오류·결과 없음·다음 페이지 실패·WebView 실패는 아이콘·제목·안내·다시 시도를 갖춘 같은 상태 화면으로 보이고, 다시 시도는 누르면 바로 로딩으로 바뀌어 겹쳐 요청하지 않음 | 완료(#10, #28, #37) |
| 6 | 저장소 선택 시 앱 안 WebView로 저장소 페이지 열기, 불러오는 동안 로딩 표시, 불러오기 실패 시 연결 문제·일반 오류 안내와 다시 시도, 뒤로 가면 목록 위치 유지 | 완료(#11, #22, #30) |
| 7 | 다음 페이지 미리 불러오기: 끝에서 5개 전 행이 보이면 요청해 이어 붙임, `min(전체 개수, 1000)` 또는 빈 페이지에서 멈춤, 불러오는 동안 목록 끝 스켈레톤 표시, 실패하면 받은 결과를 유지하고 목록 끝 다시 시도 버튼으로 같은 페이지 재요청 | 완료(#12) |
| 8 | 최근 검색어 기반 자동완성: 입력값으로 시작하는 최근 검색어를 최신순으로 제안(대소문자 무시), 검색 날짜 `MM. dd.` 표시, 선택 시 검색, 입력을 지우면 최근 검색어 목록으로 복귀 | 완료(#13) |
| 9 | 검색 화면 하나: 검색바 아래에 최근 검색어·자동완성·결과 중 하나를 표시. 포커스 중 입력이 있고 자동완성이 있으면 자동완성, 검색하면 화면 이동 없이 결과 갱신(이전 검색의 늦은 응답 무시), 취소하면 마지막 검색 결과로 복귀 | 완료(#25) |
| 10 | 썸네일 로딩: 표시 크기(36pt × 화면 배율)로 줄여 디코딩해 메모리 캐시에 보관, 같은 이미지 동시 요청은 한 번만 받음, 스크롤로 행이 다시 보이거나 재검색해도 캐시된 썸네일을 자리표시 없이 바로 표시 | 완료(#32, #33) |
| 11 | 라이트·다크 모드: 색 토큰이 모드에 따라 바뀌고, 본문·보조·주색·강조 글자가 배경 대비 4.5:1(WCAG AA) 이상 | 완료(#36) |
| 12 | 접근성: 삭제·검색어 지우기·전체삭제 터치 영역 44×44pt 이상, 최근 검색어 행은 VoiceOver에서 요소 하나(기본 동작 선택, 사용자 지정 동작 삭제), 오류·결과 없음·다음 페이지 실패가 나타나면 VoiceOver로 알림 | 완료(#38) |

## 5. 아키텍처

Clean Architecture(Repository, UseCase, Presenter)를 로컬 Swift Package `Packages/GithubSearchKit`의 모듈로 나눔. 앱 타깃은 Composition Root(`AppContainer`)로 모듈을 조립만 함.

```mermaid
flowchart TD
  App[GithubSearch 앱 타깃<br/>AppContainer 조립] --> SearchFeature
  App --> Data
  App --> DomainImpl
  DomainImpl[DomainImpl<br/>UseCase 구현] --> Domain
  SearchFeature[SearchFeature<br/>검색 화면(최근 검색어·자동완성·결과), 썸네일, WebView] --> Domain
  SearchFeature --> DesignSystem
  Data[Data<br/>Repository 구현, API] --> Domain[Domain<br/>Entity, UseCase·Repository protocol]
  DesignSystem[DesignSystem<br/>디자인 토큰]
```

- 의존 방향: 기능 모듈 → Domain ← Data, DomainImpl → Domain. UseCase 구현(`DomainImpl`)은 앱 타깃만 import함. Domain·DomainImpl은 SwiftUI, URLSession, UserDefaults를 쓰지 않음
- 검색과 검색 결과는 한 기능 모듈(`SearchFeature`, #24)의 한 화면(`SearchView`, #25)에서 보여줌. `SearchPresenter`가 결과를 맡는 `SearchResultPresenter`를 소유함
- 썸네일: `RepoThumbnail`은 SwiftUI 환경값의 `ImageLoading`만 앎. `AppContainer`가 `ImageLoader`(원본은 `URLSession`·`URLCache`, 디코딩한 이미지는 `LRUImageCache`) 하나를 만들어 넣음(#33)
- 접근 제어: 앱 타깃이 쓰는 API만 `public`, 패키지 target 사이에서만 쓰는 것(`DesignTokens` 등)은 `package`, 모듈 안에서만 쓰는 것은 `internal`·`private`
- 설계 문서: [`ai/work/5/design.md`](ai/work/5/design.md)

## 6. 기술 결정

| # | 결정 | 선택 | 이유 |
|---|---|---|---|
| 1 | 아키텍처 | Clean Architecture(Repository, UseCase, Presenter), protocol과 생성자 주입 | 계층마다 가짜를 넣어 테스트 |
| 2 | 최근 검색어 저장 | UserDefaults(JSON) | 최대 10개 소량 데이터 |
| 3 | WebView | `WKWebView`를 감싸 push | iOS 18 호환, 앱 안 내비게이션 유지 |
| 4 | 썸네일 | `ImageLoader`(캐시 우선, 같은 요청 합치기, ImageIO 다운샘플링, #33)와 `RepoThumbnail`의 캐시 동기 조회로 행이 다시 만들어져도 바로 표시. 캐시 정책은 `ImageCaching` protocol과 직접 만든 `LRUImageCache`(30MB·200개 상한, 가장 오래 안 쓴 것부터 버림, 메모리 경고 시 비움, #32) | `AsyncImage`는 이미지를 행의 상태에만 둬 `List`가 행을 다시 만들면 비어 보이고 다시 받음. 로더와 캐시 정책을 떼어 바꾸고 테스트함. `NSCache`는 버리는 시점이 정해지지 않아 상한 동작을 테스트로 판정할 수 없음 |
| 5 | 결과 표시 | 검색 화면 안에서 목록 전환(#25, 처음엔 별도 화면 push) | 화면 이동 없이 검색어를 바로 고쳐 다시 찾음. 상태 관리·테스트는 Presenter 단위로 분리 |
| 6 | 모듈화 | 로컬 패키지 하나에 target 6개 | 의존 경계를 컴파일러가 강제 |
| 7 | UseCase 인터페이스·구현 | `Domain`(protocol)과 `DomainImpl`(구현) 분리 | 기능 모듈이 구현체를 import하지 못하게 해 DIP를 컴파일 수준에서 지킴 |
| 8 | 검색바 | `.searchable` 대신 `SearchFeature` 안의 커스텀 `SearchBar` | 시안처럼 제목 아래에 두고 취소 버튼·색을 맞춤. `SearchFeature` 안에서만 쓰므로 DesignSystem에 두지 않음 |
| 9 | 접근 제어 | 필요한 최소 범위(`public`·`package`·`internal`·`private`) | 모듈 밖에 드러나는 API를 줄여 내부 변경이 다른 모듈에 퍼지지 않게 함 |
| 10 | 색 토큰 | 라이트·다크 hex 쌍을 코드의 동적 `UIColor`로 정의, 라이트 보조색 `#767676`·강조색 `#C4421A`로 조정(#36) | 값을 한 파일에 두고 대비를 테스트로 판정. 디자인 참고 보조·강조색은 흰 배경 대비가 AA 미달 |
| 11 | 글꼴·여백 토큰 | 글꼴은 역할 상수(`DesignTokens.Font`)로 두고 값은 Dynamic Type 텍스트 스타일 그대로, 섹션 헤더는 `footnote` 굵게와 보조색 하나로(#39) | 같은 역할이 화면마다 다른 값으로 갈리지 않게 함. 고정 pt 크기는 큰 글자 배율이 달라져 버림 |

결정별 대안과 버린 이유는 [`ai/work/5/design.md`](ai/work/5/design.md) "결정 기록".

## 7. 테스트와 검증

```sh
scripts/verify.sh
```

빌드(경고 0, 패키지 target 포함) → 시뮬레이터 부팅 → 테스트 실행 → 테스트 번들별 실행 수 확인. CI는 ready PR과 `main` push에서 같은 스크립트를 돌림.

Audit Viewer 파서는 `node --test "docs/tests/*.test.js"`로 따로 테스트하고, CI가 `verify.sh` 앞에서 돌림.

- 테스트 번들: `GithubSearchTests`(앱), `DomainTests`, `DataTests`, `SearchFeatureTests`(패키지)
- `DomainTests`: 최근 검색어 규칙과 자동완성 제안(`DefaultRecentSearchUseCase`), 메모리 저장소와 고정 시계로 테스트. 저장소 검색 첫 페이지·다음 페이지 이어 붙이기·1,000개 상한·마지막 페이지 뒤 요청 차단(`DefaultSearchReposUseCase`), 가짜 Repository로 테스트
- `DataTests`: `UserDefaultsRecentSearchRepository` 저장·복원, 깨진 값 처리(임시 `UserDefaults` 도메인). `GitHubRepoSearchRepository` 요청 URL·검색어 인코딩, 응답 변환, 상태 코드별 오류 변환, 연결 문제 `URLError` 변환, 요청 timeout(`URLProtocol` 스텁, 네트워크 없음)
- `SearchFeatureTests`: `SearchPresenter`의 검색·재검색·공백 무시·최근 검색어 선택·삭제·전체삭제 확인·포커스와 입력에 따른 목록 전환·취소 시 마지막 검색어 복원·자동완성 선택·날짜 형식, 가짜 `RecentSearchUseCase`·`SearchReposUseCase`로 테스트. `SearchResultPresenter`의 불러오기·결과 수 문구·결과 없음·요청 제한/연결 문제/일반 오류·취소 무시·다시 시도·저장소 선택·다음 페이지 요청 시점·중복 요청 방지·다음 페이지 실패 시 결과 유지와 재시도·새 검색어로 다시 검색(결과 교체, 늦은 이전 응답 무시), 가짜 `SearchReposUseCase`로 테스트. `RepoWebLoadState`의 불러오기 완료·실패 구분(연결 문제/일반)·취소 무시·실패한 URL로 다시 시도, 실패 상태가 아닐 때 다시 시도 무시. `SearchResultPresenter`의 다시 시도 연속 탭 1회 요청. `StateMessage`의 상태별 아이콘·제목·안내·다시 시도 여부와 VoiceOver 알림 문장. `DesignTokens.Size.minTouchTarget` 44pt 이상. `LRUImageCache`의 개수·비용 상한, 가장 오래 안 쓴 것부터 버림, 상한보다 큰 이미지 거부, 같은 키 재삽입, 메모리 경고 시 비움. `ImageLoader`의 같은 URL 동시 요청 1회, 캐시 적중 시 요청 없음, 실패 미캐시와 재요청, 다운샘플링 크기와 비용, 크기별 따로 받기, 해석 실패 오류, 호출 취소 뒤에도 캐시, 가짜 `ImageDataFetching`으로 테스트. `DesignTokens` 색의 라이트(흰 배경)·다크(검정 배경) 대비 4.5:1 이상, 주색 위 흰 글자 대비, 표면색의 모드 전환

## 8. AI 활용 개발

작성 예정: 하네스 PR 머지 후

## 9. 트레이드오프와 한계

작성 예정: 제출 전 점검

## 10. 문서

- 에이전트 규칙: [CLAUDE.md](CLAUDE.md)
- AI 활용 기록: [ai/audit.md](ai/audit.md), 타임라인 Viewer: [moon-hj.github.io/GithubSearch](https://moon-hj.github.io/GithubSearch/)
- Claude Code 대화 기록(가림 처리): [ai/transcripts/](ai/transcripts/README.md)
- 작업 문서: `ai/work/<이슈번호>/`
