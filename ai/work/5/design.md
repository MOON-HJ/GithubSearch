# 설계: GitHub 저장소 검색 앱 (#5)

- 근거: `requirements.md`(수용 기준 S1~S10, R1~R6, X1~X4), `questions.md`(Q1~Q5 모두 A안, Q6 B안)
- 규모: 화면 3개(검색 화면, 검색 결과 화면, WebView), 수용 기준 20개
- 구조: Clean Architecture. Repository, UseCase, Presenter 계층을 두고 계층 사이는 protocol과 생성자 주입으로 연결함(D1)
- 화면: 검색 화면 하나(입력, 최근 검색어, 자동완성, 결과 목록·다음 페이지)에서 목록을 전환함(D5, #25)
- 모듈: 로컬 Swift Package 하나(`Packages/GithubSearchKit`)에 계층·기능별 target 6개를 두고, 앱 타깃은 조립만 함(D6). Domain은 인터페이스(`Domain`)와 UseCase 구현(`DomainImpl`)으로 나눔(D7)

## 구조도

```mermaid
flowchart TD
  subgraph App[GithubSearch 앱 타깃]
    AppContainer
  end
  subgraph Kit[Packages/GithubSearchKit]
    subgraph SearchFeature
      SearchView --> SearchPresenter
      SearchView --> SearchResultView
      SearchPresenter -->|소유| SearchResultPresenter
      SearchResultView --> SearchResultPresenter
      SearchResultView --> RepoWebView
      SearchResultView --> RepoThumbnail
      RepoThumbnail -->|protocol| ImageLoading
      ImageLoader -.구현.-> ImageLoading
      ImageLoader -->|protocol| ImageCaching
      ImageLoader -->|protocol| ImageDataFetching
      LRUImageCache -.구현.-> ImageCaching
    end
    subgraph DesignSystem
      DesignTokens
    end
    subgraph Domain
      RecentSearchUseCase
      SearchReposUseCase
      RecentSearchRepository
      RepoSearchRepository
    end
    subgraph DomainImpl
      DefaultRecentSearchUseCase
      DefaultSearchReposUseCase
    end
    subgraph Data
      UserDefaultsRecentSearchRepository
      GitHubRepoSearchRepository
    end
  end
  SearchPresenter -->|protocol| RecentSearchUseCase
  SearchResultPresenter -->|protocol| SearchReposUseCase
  DefaultRecentSearchUseCase -.구현.-> RecentSearchUseCase
  DefaultSearchReposUseCase -.구현.-> SearchReposUseCase
  DefaultRecentSearchUseCase -->|protocol| RecentSearchRepository
  DefaultSearchReposUseCase -->|protocol| RepoSearchRepository
  UserDefaultsRecentSearchRepository -.구현.-> RecentSearchRepository
  GitHubRepoSearchRepository -.구현.-> RepoSearchRepository
  AppContainer -.조립.-> SearchView
  AppContainer -.조립.-> DefaultRecentSearchUseCase
  AppContainer -.조립.-> DefaultSearchReposUseCase
  AppContainer -.조립.-> ImageLoader
```

- 의존 방향: 기능 모듈 → Domain ← Data, DomainImpl → Domain. 기능 모듈과 Data는 UseCase 구현(`DomainImpl`)을 import하지 않고, 앱 타깃만 `DomainImpl`을 import함. `Domain`과 `DomainImpl`은 SwiftUI, URLSession, UserDefaults를 import하지 않음
- 조립: 앱 타깃의 `AppContainer`가 Data 구현체로 UseCase 구현(`DomainImpl`)을 만들고, Presenter와 화면을 만들어 넘김. 테스트는 같은 생성자에 가짜를 넣음
- 검색 화면 하나(#25): 검색과 결과를 `SearchView` 한 화면에서 보여줌. `SearchPresenter`가 `SearchResultPresenter`를 하나 소유하고 검색 때 `search(검색어)`를 부름. `AppContainer`는 `SearchPresenter`에 `RecentSearchUseCase`와 `SearchReposUseCase`를 넘겨 `SearchView` 하나만 조립함

## 모듈 구성

| # | 모듈(target) | 담는 것 | 의존 | 테스트 target |
|---|---|---|---|---|
| 1 | `Domain` | Entity, UseCase protocol, Repository protocol, `RepoSearchError` | 없음 | 없음(로직 없음) |
| 2 | `DomainImpl` | UseCase 구현(`DefaultRecentSearchUseCase`, `DefaultSearchReposUseCase`) | `Domain` | `DomainTests` |
| 3 | `Data` | Repository 구현, API DTO, URL 조립 | `Domain` | `DataTests` |
| 4 | `DesignSystem` | `DesignTokens` | 없음(SwiftUI) | 없음(상수만 있음) |
| 5 | `SearchFeature` | `SearchPresenter`, `SearchView`, `SearchContent`, `SearchResultPresenter`, `SearchResultView`, `RepoRow`, `RepoThumbnail`, `RepoWebView`, 이미지 로더·캐시(#32) | `Domain`, `DesignSystem` | `SearchFeatureTests` |
| 6 | 앱 타깃 `GithubSearch` | 진입점, `AppContainer` | 위 5개 모두 | `GithubSearchTests`(조립 스모크) |

- 모듈 경계는 `public`으로 드러낸 타입만 넘어감. 기능 모듈끼리는 서로 import하지 않음
- `Data` 모듈 이름은 `Foundation.Data`와 겹치지만 유지함(2026-12-10 사람 결정). 코드에서 `Data.<타입>`처럼 모듈 이름으로 한정하지 않음
- 패키지 하나에 target을 여럿 두어 Xcode 등록(패키지 참조, scheme 테스트 등록)을 한 번으로 줄임

### 하네스 영향(구현 전에 필요)

- `GithubSearch.xcodeproj`: 로컬 패키지 참조와 앱 타깃의 product 의존 추가
- scheme `BuildActionEntries`: 테스트 target 4개를 `buildForTesting = "YES"`로 등록(빠지면 오류 없이 건너뜀)
- `EXPECTED_TEST_BUNDLES`(`scripts/verify.sh` 기본값, `.github/workflows/ci.yml` `env`): `GithubSearchTests DomainTests DataTests SearchFeatureTests SearchResultFeatureTests`
- `CLAUDE.md` "구조"와 "명령"에 패키지 구조와 테스트 번들 목록 반영
- 위 변경은 하네스 범위라 첫 하위 이슈(`harness` 라벨)로 먼저 머지함(G1 승인)

## 계층별 책임

| # | 계층 | 담는 것 | 하지 않는 것 |
|---|---|---|---|
| 1 | Domain(`Domain`, `DomainImpl`) | Entity, UseCase(업무 규칙), Repository protocol | 화면 상태, 저장 방식, 네트워크 |
| 2 | Data | Repository 구현, API 응답 DTO와 Entity 변환, 상태 코드 해석 | 업무 규칙(중복 제거, 페이지 판정) |
| 3 | Presentation | Presenter(UseCase 결과를 화면 상태로 바꿈), View, 화면 이동, 디자인 토큰 | 업무 규칙, 저장·네트워크 직접 호출 |

## 화면 흐름

```mermaid
stateDiagram-v2
  state 검색화면 {
    [*] --> 최근검색어: 검색 전
    최근검색어 --> 자동완성: 포커스 중 입력, 제안 있음
    자동완성 --> 최근검색어: 입력 지움
    자동완성 --> 결과: 포커스 해제(취소), 검색한 적 있음
    결과 --> 자동완성: 포커스, 입력 있음, 제안 있음
    결과 --> 최근검색어: 포커스, 입력 지움
    최근검색어 --> 결과: 취소, 검색한 적 있음
    state 결과 {
      [*] --> 불러오는중
      불러오는중 --> 결과있음
      불러오는중 --> 결과없음
      불러오는중 --> 오류
      오류 --> 불러오는중: 다시 시도
      결과있음 --> 다음페이지: 끝 근처까지 스크롤
      다음페이지 --> 결과있음
    }
  }
  검색화면 --> WebView: 저장소 선택
  WebView --> 검색화면: 뒤로
```

- 목록 전환 규칙(#25 Q5): 포커스 중이면 입력이 있고 자동완성 제안이 있을 때 자동완성, 입력이 비면 최근 검색어. 그 밖에는 검색한 적이 있으면 결과, 없으면 최근 검색어. 취소는 포커스를 풀고 입력을 마지막 검색어로 되돌림
- 검색 실행(search 버튼, 최근 검색어·자동완성 선택): 화면 이동 없이 `SearchResultPresenter.search(검색어)`로 결과를 바꿈. 이전 검색의 늦은 응답은 버림
- 결과 → WebView: `SearchResultPresenter`의 선택된 저장소 값과 `navigationDestination(item:)`으로 이동함
- 기본 요구사항 단계의 `자동완성`은 빈 목록이고, X1·X2 이슈에서 채움. `다음페이지`는 X3·X4 이슈에서 추가함

## 구성 요소

| # | 모듈 | 구성 요소 | 종류 | 책임 | 둔 이유 | 수용 기준 |
|---|---|---|---|---|---|---|
| 1 | Domain | `RecentSearch` | Entity struct | 검색어와 검색 시각 | 저장, 표시, 자동완성이 같은 데이터를 씀 | S1~S8, X2 |
| 2 | Domain | `GitHubRepo`, `RepoSearchPage` | Entity struct | 저장소(이름, 소유자 login, 썸네일 URL, 웹 URL)와 한 페이지 결과(전체 개수, 항목) | 화면과 UseCase가 API 형식에 묶이지 않게 함 | R2, R3, R4 |
| 3 | Domain | `RecentSearchRepository` | protocol | 최근 검색어 목록 읽기와 쓰기 | 저장 방식(UserDefaults)을 Domain에서 떼고, 테스트에서 메모리 구현으로 바꿈 | S5~S7 |
| 4 | Domain | `RepoSearchRepository` | protocol | 검색어와 페이지로 `RepoSearchPage`를 돌려줌, 실패 시 `RepoSearchError`(요청 제한, 연결 문제, 네트워크, 응답 해석) | 네트워크 없이 UseCase를 테스트 | R1~R6, X3 |
| 5 | Domain, DomainImpl | `RecentSearchUseCase` | protocol(`Domain`) + 구현(`DomainImpl`) | 기록(앞뒤 공백 제거, 대소문자 무시 중복 제거, 맨 위, 최대 10개), 개별·전체 삭제, 최신순 목록, 접두어 제안 | 최근 검색어 규칙(Q2, S2~S6)을 한곳에서 테스트 | S2~S6, S8, S10, X1 |
| 6 | Domain, DomainImpl | `SearchReposUseCase` | protocol(`Domain`) + 구현(`DomainImpl`) | 첫 페이지 검색, 다음 페이지 요청, 다음 페이지 유무 판정(불러온 개수와 `min(전체 개수, 1000)` 비교), 마지막 페이지 뒤 요청 차단 | 페이지 규칙(X3)을 화면과 떼어 테스트 | R1, R2, X3 |
| 7 | Data | `UserDefaultsRecentSearchRepository` | 구현 | `RecentSearch` 배열을 JSON으로 UserDefaults에 저장 | 앱 재시작 후 유지(S7) | S7 |
| 8 | Data | `GitHubRepoSearchRepository`, `RepoSearchResponseDTO` | 구현 | URL 조립, `URLSession` 호출, DTO 디코딩과 Entity 변환, 403·429를 요청 제한으로, 오프라인·timeout 등 `URLError` 7종을 연결 문제로 변환, 요청 timeout 15초(#28) | 실제 API 연결 | R2, R3, R6 |
| 9 | SearchFeature | `SearchPresenter` | `@Observable` `@MainActor` class | 입력값, 포커스, 최근 검색어 목록, 자동완성 목록, 보일 목록(최근 검색어·자동완성·결과) 판정. 검색 실행(공백 무시, 최근 검색어 기록, 결과 Presenter에 검색 요청), 취소, 최근 검색어 선택·삭제 | 검색 화면 규칙을 View 없이 테스트 | S1~S10, X1, X2 |
| 10 | SearchFeature | `SearchResultPresenter` | `@Observable` `@MainActor` class | 현재 검색어의 결과 상태(불러오는 중, 결과, 결과 없음, 오류, 다음 페이지 로딩), 새 검색어로 다시 검색(늦은 응답 무시), 다시 시도, 다음 페이지 요청 시점. `SearchPresenter`가 소유 | 결과 화면 규칙을 View 없이 테스트 | R1, R2, R5, R6, X3, X4 |
| 11 | SearchFeature | `SearchView`, `SearchBar` | SwiftUI View | `NavigationStack`, 커스텀 검색바(포커스를 Presenter와 동기화), 최근 검색어·자동완성·결과 중 하나 표시, 전체 삭제. 작은 버튼은 누르는 영역 44pt, 최근 검색어 행은 VoiceOver 요소 하나(#38) | 검색 화면 하나 | S1, S5, S6, S8, X1, X2 |
| 12 | SearchFeature | `SearchResultView`, `RepoRow` | SwiftUI View | 결과 수, 결과 목록, 결과 없음·오류 상태, 다음 페이지 로딩 표시. 오류·결과 없음·다음 페이지 실패는 `StateMessageView`로 그림(#37) | `SearchView` 안의 결과 영역 | R1~R3, R5, R6, X4 |
| 13 | SearchFeature | `RepoThumbnail` | SwiftUI View | URL 하나로 썸네일 표시. 환경값(`\.imageLoader`)의 `ImageLoading`으로 표시 크기에 맞춘 이미지를 받음. 그릴 때 캐시를 동기로 먼저 읽어 행이 다시 만들어져도 자리표시 없이 바로 표시, 불러온 이미지는 URL과 짝지어 보관해 다른 URL 행에 이전 이미지가 보이지 않음(#32, #33) | 이미지 로딩을 이 파일 하나에 가둬 나중에 커스텀 로더·캐시로 바꿔도 `RepoRow`가 바뀌지 않게 함(D4) | R3 |
| 14 | SearchFeature | `RepoWebView`, `RepoWebLoadState` | `UIViewRepresentable`(WKWebView), 값 타입 | 저장소 웹 URL 표시, 불러오기 실패 안내와 다시 시도(실패한 URL, #30). 다시 시도는 실패 상태에서만 진행(#37) | 요구사항이 WebView를 지정 | R4 |
| 14-1 | SearchFeature | `StateMessage`, `StateMessageView` | 값 타입, SwiftUI View | 상태별 아이콘·제목·안내·다시 시도 여부와 그 표시(전체 화면·목록 행 두 크기). 결과 화면과 WebView 실패가 같이 씀(#37). 나타나거나 바뀔 때 VoiceOver로 제목·안내를 알림(#38) | 상태 화면 구성을 한곳에 둠 | R3, R4, R6 |
| 15 | DesignSystem | `DesignTokens` | 상수 | 주색, 본문색, 보조색, radius, 간격. 색은 라이트·다크 hex 쌍의 동적 `UIColor`이고 본문·보조·주색은 양쪽 배경에서 대비 4.5:1 이상(#36). 최소 터치 영역 44pt(#38). 글꼴 역할(`Font`, Dynamic Type 텍스트 스타일)(#39) | Q4 토큰을 한곳에 모음 | Q4 |
| 16 | App | `AppContainer` | struct | Data 구현체, UseCase, Presenter, 이미지 로더 조립 | 의존성 주입 지점을 하나로 둠 | 전체 |
| 17 | SearchFeature | `ImageLoading`, `ImageLoader` | protocol + `actor` | URL과 최대 픽셀 크기로 이미지 반환. 캐시 적중이면 네트워크 없이 반환, 같은 키의 진행 중 요청은 하나로 합침, 실패는 캐시하지 않음. 캐시만 동기로 읽는 `cachedImage`도 제공. 기다리던 호출이 취소돼도 진행 중 요청은 끝까지 받아 캐시에 넣음(#32, #33) | 중복 요청 방지와 캐시 사용 순서를 한곳에서 테스트 | R3 |
| 18 | SearchFeature | `ImageCaching`, `LRUImageCache` | protocol + class(`Mutex`) | 디코딩한 이미지를 비용(바이트)·개수 상한 안에서 보관, 넘으면 가장 오래 안 쓴 것부터 버림, 메모리 경고 알림에 모두 비움(#32) | 캐시 정책을 로더와 떼어 교체·테스트 | R3 |
| 19 | SearchFeature | `ImageDataFetching`, `ImageDownsampler` | protocol(`URLSession` 채택) + 함수 | 원본 데이터 받기(디스크 캐시는 `URLCache`), ImageIO로 최대 픽셀 크기에 맞춰 디코딩(#32) | 네트워크를 가짜로 바꾸고, 디코딩 메모리를 줄임 | R3 |

- UseCase는 Repository 호출만 넘기지 않음. 각 UseCase가 맡은 규칙(최근 검색어 규칙, 페이지 판정)이 있고, 규칙이 없는 동작(WebView 열기)은 UseCase를 만들지 않음
- 시각은 `RecentSearchUseCase`에 `now: () -> Date`로 주입해 정렬과 날짜 테스트를 고정함
- 이미지 로더(#32): `AppContainer`가 `ImageLoader`(`URLSession.shared`, `LRUImageCache`)를 하나 만들어 SwiftUI 환경값으로 넣고, `RepoThumbnail`은 환경값의 `ImageLoading`만 앎. 쓰는 기능이 하나라 `SearchFeature` 안에 두고, 다른 기능이 쓰게 되면 별도 target으로 옮김(D8)

## 테스트 대체 지점

| # | 테스트 대상 | 바꾸는 것 | 무엇으로 | 확인하는 것 |
|---|---|---|---|---|
| 1 | `RecentSearchUseCase` | `RecentSearchRepository` | 메모리 구현 | 중복 제거, 최대 10개, 최신순, 삭제, 공백 입력 무시 |
| 2 | `RecentSearchUseCase` | `Date()` | 고정 시각 클로저 | 최신순 정렬, 날짜 |
| 3 | `SearchReposUseCase` | `RepoSearchRepository` | 응답을 미리 정한 가짜 | 페이지 이어 붙이기, 1,000개 상한, 마지막 페이지 뒤 요청 차단 |
| 4 | `SearchPresenter` | `RecentSearchUseCase`, `SearchReposUseCase` | 결과를 미리 정한 가짜 | 검색 실행 때 기록과 결과 요청, 공백 입력 무시, 포커스·입력에 따른 목록 전환, 취소, 최근 검색어 선택·삭제 |
| 5 | `SearchResultPresenter` | `SearchReposUseCase` | 결과를 미리 정한 가짜 | 상태 전환, 결과 없음, 오류·요청 제한·연결 문제 표시, 다시 시도, 다음 페이지 |
| 6 | `UserDefaultsRecentSearchRepository` | `UserDefaults.standard` | `UserDefaults(suiteName:)` 임시 도메인 | 저장 후 새 인스턴스로 읽어 S7 |
| 7 | `GitHubRepoSearchRepository` | `URLSession` 응답 | `URLProtocol` 스텁 | URL과 쿼리, DTO 변환, 403·429 변환, 연결 문제 `URLError` 변환, timeout 설정 |
| 8 | `ImageLoader` | `ImageDataFetching`, `ImageCaching` | 호출 수를 세고 `Gate`로 응답을 붙잡는 가짜, 실제 `LRUImageCache` | 같은 URL 동시 요청 1회, 캐시 적중 시 요청 없음, 실패는 캐시하지 않음, 다운샘플링 크기, 호출 취소 뒤에도 캐시에 들어감, `cachedImage` 동기 조회 |
| 9 | `LRUImageCache` | 메모리 경고 알림 | 테스트용 `NotificationCenter` | 비용·개수 상한, LRU 순서, 알림 시 비움 |

- View(`SearchView`, `SearchResultView`, `RepoThumbnail`, `RepoWebView`)는 단위 테스트하지 않고 시뮬레이터 수동 확인과 스크린샷으로 판정함. WebView 불러오기 상태 규칙은 `RepoWebLoadState`로 테스트함(#30)

## 결정 기록

### D1. 아키텍처
- A안: Clean Architecture(Repository, UseCase, Presenter), protocol과 생성자 주입
  - 이점: 계층별 책임과 의존 방향이 분명하고, 계층마다 가짜를 넣어 테스트하기 쉬움 / 한계점: 화면 하나 규모에 파일과 protocol 수가 늘어남
- B안: `@Observable` ViewModel 하나 + protocol 두 개
  - 이점: 파일 수가 적고 단순함 / 한계점: 업무 규칙과 화면 상태가 한 타입에 섞여 커짐
- C안: TCA(The Composable Architecture)
  - 이점: 상태와 효과 테스트 도구가 강함 / 한계점: 외부 의존성과 학습 비용
- 사람의 선택: A안. 설계 문서 코멘트로 Clean Architecture 기반 Repository, UseCase, Presenter 계층과 의존성 분리·주입을 요청함(2026-12-10)
- 영향: 처음 추천한 B안보다 구성 요소가 늘어남(D5 반영 후 16개). 넘기기만 하는 UseCase가 생기지 않도록 UseCase마다 규칙을 둠

### D2. 최근 검색어 저장
- A안: UserDefaults에 JSON(Codable) **(추천)**
  - 이점: 최대 10개 소량 데이터에 충분하고 테스트가 쉬움 / 한계점: 데이터가 많아지면 맞지 않음
- B안: SwiftData
  - 이점: 모델 확장이 쉬움 / 한계점: 10개 목록에 스키마와 컨테이너 설정이 과하고 테스트 준비가 무거움
- C안: Application Support 폴더의 JSON 파일
  - 이점: 데이터가 커져도 유연함 / 한계점: 파일 입출력과 오류 처리 코드가 늘어남
- 사람의 선택: A - 최대 10개의 소량 데이터를 저장하는 요구사항에 적합하며, 구현 복잡도가 낮고 의존성 분리를 통한 테스트 용이성 확보가 가능

### D3. WebView 구현
- A안: `WKWebView`를 `UIViewRepresentable`로 감싸 내비게이션으로 push **(추천)**
  - 이점: 요구사항의 "WebView"를 그대로 충족하고 앱 안 내비게이션과 이어짐 / 한계점: 로딩 표시를 직접 처리함
- B안: `SFSafariViewController`
  - 이점: 구현이 짧고 Safari 기능을 제공함 / 한계점: WebView 요구사항 해석이 갈릴 수 있음
- C안: SwiftUI `WebView`
  - 이점: 순수 SwiftUI / 한계점: iOS 26 이상이라 최소 iOS 18과 맞지 않음
- 사람의 선택: A - 최소 지원 버전인 iOS 18과 호환되며, 앱 내 내비게이션 흐름의 일관성을 유지할 수 있음

### D4. 썸네일 이미지 로딩
- A안: `AsyncImage` + 자리표시 원 **(추천)**
  - 이점: 의존성과 추가 코드가 없음 / 한계점: 메모리 캐시가 약해 스크롤 때 다시 받을 수 있음(`URLCache`가 일부 보완)
- B안: 직접 만든 이미지 로더와 `NSCache`
  - 이점: 캐시를 제어함 / 한계점: 코드와 테스트가 늘어남
- C안: Kingfisher 등 외부 라이브러리
  - 이점: 캐시와 다운샘플링 완성도가 높음 / 한계점: 외부 의존성이 생기고 직접 구현 역량이 덜 드러남
- 사람의 선택: A - 초기 구현 복잡도를 최소화하되, 추후 커스텀 이미지 로더 및 캐시 정책을 적용할 수 있도록 이미지 로딩 구현을 분리하고 확장성을 고려할 것
- 영향: 썸네일 표시를 `RepoThumbnail` View 하나로 분리함(구성 요소 13번). 공통 디자인 요소가 아니라 결과 화면 전용 View라 `DesignSystem`이 아닌 `SearchResultFeature`에 둠(2026-12-10 사람 결정)

### D5. 결과 표시 위치
- A안: 검색 화면 하나 안에서 상태로 전환(예시 화면과 같음) **(추천)**
  - 이점: 예시 화면과 같고 `.searchable`의 취소와 입력 흐름을 그대로 씀 / 한계점: View 하나가 상태 분기를 가짐
- B안: 결과를 별도 화면으로 push
  - 이점: 화면별 코드가 나뉨 / 한계점: 예시 화면과 다르고 입력을 고치려면 뒤로 가야 함
- C안: 결과를 시트로 표시
  - 이점: 구현이 단순함 / 한계점: 검색 흐름이 끊김
- 사람의 선택: B - 검색 화면과 검색 결과 화면의 책임을 명확하게 분리하여 화면별 상태 관리, 테스트 용이성 및 유지보수성을 확보
- 영향: `SearchResultPresenter`와 `SearchResultView`를 따로 두고 `NavigationStack` 경로로 이동함. 예시 화면과 달리 결과 화면에서 검색어를 고치려면 뒤로 가야 함
- 검색 화면 하나로 변경(2026-12-11, #25): 결과에서 검색어를 바로 고쳐 다시 찾도록 검색과 결과를 한 화면에 두고, 포커스 중 자동완성이 있으면 보여줌(사람 요청, #25 Q4~Q6 A안). 위 B안을 대체함. 책임 분리는 Presenter 단위로 유지함: `SearchPresenter`가 입력·목록 전환·최근 검색어 기록을, 소유한 `SearchResultPresenter`가 결과·페이지를 맡음. `SearchRoute`와 결과 화면 생성 클로저는 없앰

### D6. 모듈화 단위
- A안: 로컬 패키지 하나(`GithubSearchKit`)에 계층·기능별 target 5개
  - 이점: 컴파일러가 모듈 경계를 강제하고, Xcode 등록이 한 번이라 하네스 변경이 적음 / 한계점: 패키지 단위로 따로 버전을 관리할 수는 없음
- B안: 계층·기능마다 별도 로컬 패키지 5개
  - 이점: 패키지 단위로 완전히 독립 / 한계점: 패키지 참조와 scheme 등록이 5번, `Package.swift` 5개 관리
- C안: 앱 타깃 하나에 폴더로만 구분
  - 이점: 설정 변경 없음 / 한계점: 의존 경계를 컴파일러가 막아 주지 않음
- 사람의 선택: A안. Swift Package 단위 모듈화(설계 문서 코멘트), 패키지 하나에 target 5개(G1 승인, 2026-12-10)
- 하네스 변경: 하위 이슈 중 첫 번째 `harness` 이슈(패키지 골격과 테스트 등록)로 먼저 머지함(G1 승인)
- 영향: 모듈 구성 표와 하네스 영향 절 추가, 구성 요소 표의 계층 열을 모듈 열로 바꿈
- 기능 모듈 분리 재확인(2026-12-10): 과제 규모에서는 분리 비용이 더 클 수 있으나, 단기 구현 효율보다 책임 분리와 의존성 경계를 우선함. `SearchFeature`와 `SearchResultFeature`를 별도 모듈로 두어 컴파일 수준 의존성 제어, 독립 테스트 환경, 확장성을 확보하고, 모듈 간 연결은 Composition Root(`AppContainer`)가 맡음
  - 받아들인 한계: 화면 이동을 클로저로 간접 연결, 조립 대상 타입의 `public` 노출, 모듈마다 target·scheme 등록 비용
- 기능 모듈 통합(2026-12-10, #24): 결과 화면에도 검색바와 재검색이 들어가 두 화면이 검색 흐름 하나를 이루므로 `SearchResultFeature`를 `SearchFeature`로 합침(사람 결정, #25 Q1). 위 "기능 모듈 분리 재확인" 결정을 대체함. 결과 화면 생성 클로저 연결은 동작 변경을 피하려고 그대로 둠

### D7. UseCase 인터페이스와 구현의 모듈 위치
- A안: 한 모듈(`Domain`)에 두고 "기능 모듈은 구현체를 참조하지 않음" 규칙으로 지킴
  - 이점: 모듈 수 최소 / 한계점: DIP를 컴파일러가 강제하지 못하고, 구현 변경이 의존 모듈 재빌드로 이어질 수 있음
- B안: `Domain`(Entity, protocol, 오류)와 `DomainImpl`(UseCase 구현)으로 분리
  - 이점: 기능 모듈과 Data가 구현체를 import할 수 없어 DIP가 컴파일 수준에서 지켜지고, 구현 변경이 그 모듈들에 닿지 않음 / 한계점: target 1개와 앱 product 의존 1개 추가
- C안: UseCase마다 인터페이스·구현 모듈 쌍
  - 이점: 변경 영향이 가장 좁음 / 한계점: 모듈 4개 이상, 과제 규모에 과함
- 사람의 선택: B안(Q6, 2026-12-10)
- 영향: 모듈 6개. 인터페이스 모듈이 `Domain`, 구현 모듈이 `DomainImpl`(이름은 2026-12-10 사람 결정). 테스트 target과 scheme 등록은 그대로이고(`DomainTests`가 `DomainImpl`을 테스트), 앱 타깃 product 의존에 `DomainImpl`을 더함. #7에서 함께 반영

## 규모 점검

- 구성 요소 16개(화면 3개, Presenter 2개, UseCase 2개, Repository 2개와 구현 2개, Entity, 공통 View·토큰, 조립), 모듈 6개 + 앱 타깃
- protocol 4개(Repository 2개, UseCase 2개)는 모두 테스트 대체 지점(표 1, 3, 4, 5번)임
- UseCase 2개는 각자 규칙을 가짐(최근 검색어 규칙, 페이지 판정). 넘기기만 하는 UseCase는 없음
- 수용 기준마다 담당 구성 요소가 있음(구성 요소 표 마지막 열)
- 하네스 원칙("위임만 하는 계층은 만들지 않음")과의 관계: 계층, 화면, 모듈 수는 사람 결정(D1, D5, D6, D7)으로 정했고, 원칙은 UseCase마다 규칙을 두는 방식으로 지킴

### D8. 썸네일 이미지 로더와 캐시(#32, D4 확장)
- 맥락: D4에서 `AsyncImage`로 시작하고 나중에 로더·캐시로 바꿀 수 있게 `RepoThumbnail`에 가둠. #32에서 중복 요청 방지, 메모리 관리, 캐시 재사용, 테스트 용이성을 위해 바꿈. 세부 결정은 `ai/work/32/questions.md` Q1~Q4
- 모듈 위치(Q1): A안 `SearchFeature` 안에 protocol과 구현 / B안 새 target `ImageLoading` / C안 `DesignSystem`
  - 사람의 선택: A - 현재 규모에서는 기존 타깃을 유지하고, 향후 기능 확장과 독립적인 책임 분리가 필요한 시점에 별도 타깃으로 분리
- 캐시 단계(Q2): A안 디코딩 이미지 메모리 캐시 + 원본은 `URLCache` / B안 메모리 + 직접 만든 디스크 캐시 / C안 메모리만
  - 사람의 선택: A - 디코딩 이미지의 메모리 캐시만 직접 구현해 구현 복잡도를 최소화
- 상한과 비우기(Q3): A안 직접 만든 LRU(30MB·200개, 메모리 경고 시 비움) / B안 `NSCache` / C안 상한 없음
  - 사람의 선택: A - 용량·개수 상한을 명확히 제어하고 제거 정책의 예측 가능성과 테스트 용이성을 확보
- 다운샘플링(Q4): A안 ImageIO 썸네일 디코딩 / B안 `preparingThumbnail(of:)` / C안 줄이지 않음
  - 사람의 선택: A - 표시 크기에 맞게 디코딩해 메모리 사용량과 로딩 비용을 최소화
- 영향: 구성 요소 17~19 추가, 테스트 대체 지점 8~9 추가. 캐시 키는 URL과 최대 픽셀 크기. 행이 사라져도 같은 URL을 기다리는 다른 행이 있을 수 있어 진행 중 요청은 취소하지 않음
- 스크롤 중 썸네일이 사라지는 문제(2026-12-11 사람 요청, #33)
  - 원인: `List`는 화면 밖 행의 View 상태를 버리고 다시 보일 때 새로 만듦. `AsyncImage`는 불러온 이미지를 자기 `@State`에만 두어 행이 다시 만들어지면 빈 상태(자리표시)로 돌아가 다시 요청·디코딩함. 빠르게 스크롤하면 행이 사라질 때 요청이 취소돼 멈출 때까지 이미지가 비어 있음. 재검색으로 행이 바뀌어도 같음
  - 대응: `ImageLoading`에 캐시 동기 조회(`cachedImage`)를 더하고 `RepoThumbnail`이 그릴 때 먼저 읽음. 비동기 결과는 URL과 짝지어 보관하고 현재 URL과 같을 때만 씀. 로더의 진행 중 요청은 행의 `task`가 취소돼도 끝까지 받아 캐시에 넣어, 행이 돌아오면 바로 보임

## 참고 사실

- GitHub 검색 API는 한 페이지 기본 30개이고, 검색어 하나당 최대 1,000개까지만 받을 수 있음. 구현 때 공식 문서로 다시 확인함
