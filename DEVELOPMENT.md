# GithubSearch 개발 문서

방문자용 요약은 [README](README.md).

## 1. 아키텍처

Clean Architecture(Repository, UseCase, Presenter)를 로컬 Swift Package `Packages/GithubSearchKit`의 모듈로 나눔. 앱 타깃은 Composition Root(`AppContainer`)로 모듈을 조립만 함.

```mermaid
flowchart TD
  App[GithubSearch 앱 타깃<br/>AppContainer 조립] --> SearchFeature
  App --> Data
  App --> DomainImpl
  DomainImpl[DomainImpl<br/>UseCase 구현] --> Domain
  SearchFeature["SearchFeature<br/>검색 화면(최근 검색어·자동완성·결과), 썸네일, WebView"] --> Domain
  SearchFeature --> DesignSystem
  Data[Data<br/>Repository 구현, API] --> Domain[Domain<br/>Entity, UseCase·Repository protocol]
  DesignSystem[DesignSystem<br/>디자인 토큰]
```

- 의존 방향: 기능 모듈 → Domain ← Data, DomainImpl → Domain. UseCase 구현(`DomainImpl`)은 앱 타깃만 import함. Domain·DomainImpl은 SwiftUI, URLSession, UserDefaults를 쓰지 않음
- 검색과 검색 결과는 한 기능 모듈(`SearchFeature`, #24)의 한 화면(`SearchView`, #25)에서 보여줌. `SearchPresenter`가 결과를 맡는 `SearchResultPresenter`를 소유함
- 썸네일: `RepoThumbnail`은 SwiftUI 환경값의 `ImageLoading`만 앎. `AppContainer`가 `ImageLoader`(원본은 `URLSession`·`URLCache`, 디코딩한 이미지는 `LRUImageCache`) 하나를 만들어 넣음(#33)
- 접근 제어: 앱 타깃이 쓰는 API만 `public`, 패키지 target 사이에서만 쓰는 것(`DesignTokens` 등)은 `package`, 모듈 안에서만 쓰는 것은 `internal`·`private`
- 설계 문서: [`ai/work/5/design.md`](ai/work/5/design.md)

## 2. 기술 결정

| # | 결정 | 선택 | 이유 |
|---|---|---|---|
| 1 | 아키텍처 | Clean Architecture(Repository, UseCase, Presenter), protocol과 생성자 주입 | 계층마다 가짜를 넣어 테스트 |
| 2 | 최근 검색어 저장 | UserDefaults(JSON) | 최대 10개 소량 데이터 |
| 3 | WebView | `WKWebView`를 감싸 push | iOS 18 호환, 앱 안 내비게이션 유지 |
| 4 | 썸네일 | `ImageLoader`(캐시 우선, 같은 요청 합치기, ImageIO 다운샘플링, #33)와 `RepoThumbnail`의 캐시 동기 조회로 행이 다시 만들어져도 바로 표시. 캐시 정책은 `ImageCaching` protocol과 직접 만든 `LRUImageCache`(30MB·200개 상한, 가장 오래 안 쓴 것부터 버림, 메모리 경고 시 비움, #32) | `AsyncImage`는 이미지를 행의 상태에만 둬 `List`가 행을 다시 만들면 비어 보이고 다시 받음. 로더와 캐시 정책을 떼어 바꾸고 테스트함. `NSCache`는 버리는 시점이 정해지지 않아 상한 동작을 테스트로 판정할 수 없음 |
| 5 | 결과 표시 | 검색 화면 안에서 목록 전환(#25, 처음엔 별도 화면 push) | 화면 이동 없이 검색어를 바로 고쳐 다시 찾음. 상태 관리·테스트는 Presenter 단위로 분리 |
| 6 | 모듈화 | 로컬 패키지 하나에 target 5개(테스트 target 3개 별도) | 의존 경계를 컴파일러가 강제 |
| 7 | UseCase 인터페이스·구현 | `Domain`(protocol)과 `DomainImpl`(구현) 분리 | 기능 모듈이 구현체를 import하지 못하게 해 DIP를 컴파일 수준에서 지킴 |
| 8 | 검색바 | `.searchable` 대신 `SearchFeature` 안의 커스텀 `SearchBar` | 시안처럼 제목 아래에 두고 취소 버튼·색을 맞춤. `SearchFeature` 안에서만 쓰므로 DesignSystem에 두지 않음 |
| 9 | 접근 제어 | 필요한 최소 범위(`public`·`package`·`internal`·`private`) | 모듈 밖에 드러나는 API를 줄여 내부 변경이 다른 모듈에 퍼지지 않게 함 |
| 10 | 색 토큰 | 라이트·다크 hex 쌍을 코드의 동적 `UIColor`로 정의, 라이트 보조색 `#767676`·강조색 `#C4421A`로 조정(#36) | 값을 한 파일에 두고 대비를 테스트로 판정. 디자인 참고 보조·강조색은 흰 배경 대비가 AA 미달 |
| 11 | 글꼴·여백 토큰 | 글꼴은 역할 상수(`DesignTokens.Font`)로 두고 값은 Dynamic Type 텍스트 스타일 그대로, 섹션 헤더는 `footnote` 굵게와 보조색 하나로(#39) | 같은 역할이 화면마다 다른 값으로 갈리지 않게 함. 고정 pt 크기는 큰 글자 배율이 달라져 버림 |

결정별 대안과 버린 이유는 [`ai/work/5/design.md`](ai/work/5/design.md) "결정 기록".

## 3. 테스트와 검증

```sh
scripts/verify.sh
```

빌드(경고 0, 패키지 target 포함) → 시뮬레이터 부팅 → 테스트 실행 → 테스트 번들별 실행 수 확인. CI는 ready PR과 `main` push에서 같은 스크립트를 돌림.

Audit Viewer 파서는 `node --test "docs/tests/*.test.js"`로 따로 테스트하고, CI가 `verify.sh` 앞에서 돌림.

- 테스트 번들: `GithubSearchTests`(앱), `DomainTests`, `DataTests`, `SearchFeatureTests`(패키지)
- `DomainTests`: 최근 검색어 규칙과 자동완성 제안(`DefaultRecentSearchUseCase`), 메모리 저장소와 고정 시계로 테스트. 저장소 검색 첫 페이지·다음 페이지 이어 붙이기·1,000개 상한·마지막 페이지 뒤 요청 차단(`DefaultSearchReposUseCase`), 가짜 Repository로 테스트
- `DataTests`: `UserDefaultsRecentSearchRepository` 저장·복원, 깨진 값 처리(임시 `UserDefaults` 도메인). `GitHubRepoSearchRepository` 요청 URL·검색어 인코딩, 응답 변환, 상태 코드별 오류 변환, 연결 문제 `URLError` 변환, 요청 timeout(`URLProtocol` 스텁, 네트워크 없음)
- `SearchFeatureTests`: `SearchPresenter`의 검색·재검색·공백 무시·최근 검색어 선택·삭제·전체삭제 확인·포커스와 입력에 따른 목록 전환·취소 시 마지막 검색어 복원·자동완성 선택·날짜 형식, 가짜 `RecentSearchUseCase`·`SearchReposUseCase`로 테스트. `SearchResultPresenter`의 불러오기·결과 수 문구·결과 없음·요청 제한/연결 문제/일반 오류·취소 무시·다시 시도·저장소 선택·다음 페이지 요청 시점·중복 요청 방지·다음 페이지 실패 시 결과 유지와 재시도·새 검색어로 다시 검색(결과 교체, 늦은 이전 응답 무시), 가짜 `SearchReposUseCase`로 테스트. `RepoWebLoadState`의 불러오기 완료·실패 구분(연결 문제/일반)·취소 무시·실패한 URL로 다시 시도, 실패 상태가 아닐 때 다시 시도 무시. `SearchResultPresenter`의 다시 시도 연속 탭 1회 요청. `StateMessage`의 상태별 아이콘·제목·안내·다시 시도 여부와 VoiceOver 알림 문장. `DesignTokens.Size.minTouchTarget` 44pt 이상. `LRUImageCache`의 개수·비용 상한, 가장 오래 안 쓴 것부터 버림, 상한보다 큰 이미지 거부, 같은 키 재삽입, 메모리 경고 시 비움. `ImageLoader`의 같은 URL 동시 요청 1회, 캐시 적중 시 요청 없음, 실패 미캐시와 재요청, 다운샘플링 크기와 비용, 크기별 따로 받기, 해석 실패 오류, 호출 취소 뒤에도 캐시, 가짜 `ImageDataFetching`으로 테스트. `DesignTokens` 색의 라이트(흰 배경)·다크(검정 배경) 대비 4.5:1 이상, 주색 위 흰 글자 대비, 표면색의 모드 전환

## 4. AI 활용 개발

Claude Code가 구현하고, 사람은 정해진 게이트에서 판단만 함. 규칙 원문은 [CLAUDE.md](CLAUDE.md).

```mermaid
flowchart LR
  I[GitHub 이슈] --> R[req<br/>요구사항·질문지] --> P[plan<br/>G1 설계·G2 계획] --> T[tdd<br/>G4 Green] --> PR[pr<br/>G6 PR·머지]
  T -. 이슈마다 반복 .-> PR
```

| # | 단계 | AI가 하는 일 | 사람이 하는 일 |
|---|---|---|---|
| 1 | `req` | 자료 정리, Given/When/Then 수용 기준, 결정 질문(A/B/C안·추천) | 자료 제공, 질문지 답변 |
| 2 | `plan` | 설계(`design.md`), 이슈 단위 계획(`plan.md`) | G1·G2 승인, 이슈 발행 확인 |
| 3 | `tdd` | 실패 테스트 → 구현 → `scripts/verify.sh` | 막혔을 때만 |
| 4 | `pr` | 문서 갱신, PR 본문, 셀프리뷰 코멘트 | 작업 이유 답변, push·PR·머지 확인, 리뷰 반영 선택 |

- skill([`.claude/skills/`](.claude/skills))은 순서와 게이트만 관리하고, 읽고 쓰는 일은 subagent([`.claude/agents/`](.claude/agents))에 맡김
- AI 결과를 그대로 믿지 않는 장치
  - TDD: 새 테스트가 의도한 이유로 먼저 실패해야 구현을 시작함. G4는 경고 0과 번들별 실행 수까지 자동 판정
  - 반증: 리뷰 지적은 별도 subagent(`refuter`)가 반증해 살아남은 것만 반영
  - `unverified`: 수동 확인 전인 항목은 코드 검토만으로 통과 처리하지 않음
  - 기록: 사람 입력, AI 출력, 결정, 게이트 결과를 [ai/audit.md](ai/audit.md)에 시간순으로 남김. [Audit Viewer](https://moon-hj.github.io/GithubSearch/)에서 타임라인으로 봄. 대화 원문은 [ai/transcripts/](ai/transcripts/README.md)
- 이슈별 질문지·설계·계획·스크린샷: `ai/work/<이슈번호>/`

## 5. 트레이드오프와 한계

| # | 선택 | 대가 | 바꿀 조건 |
|---|---|---|---|
| 1 | GitHub 토큰 없이 검색 API 호출 | 분당 10회 제한. 넘으면 "요청 한도 초과" 화면 | 로그인·토큰 입력 기능을 넣을 때 |
| 2 | GitHub 검색 API를 그대로 사용 | 결과는 최대 1,000개까지만 불러옴 | 검색 조건(언어·정렬 등)으로 범위를 좁히는 기능을 넣을 때 |
| 3 | 상태 화면 재현용 fixture 장치를 앱에 두지 않음(#44) | WebView 실패 화면, 다크 모드 스크린샷은 문서에 없음. 상태 화면은 테스트와 실제 API 재현으로만 확인 | 상태 화면이 늘거나 UI 테스트를 도입할 때 |
| 4 | 최근 검색어를 UserDefaults에 저장 | 기기 안에만 남고 기기 간 동기화 없음 | 계정·iCloud 동기화가 필요할 때 |
| 5 | CI 러너는 iOS 26.5(iPhone 17 Pro), 로컬은 iOS 27로 검증 | 두 런타임 사이 차이는 각 환경에서만 드러남. 러너의 Xcode 버전은 확인 필요 | 러너에 같은 런타임을 설치할 때 |
