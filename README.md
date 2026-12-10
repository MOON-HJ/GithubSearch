# GithubSearch

## 1. 개요

GitHub 저장소 검색 iOS 앱. 검색어를 입력하면 GitHub 검색 API로 저장소를 찾아 목록으로 보여주고, 최근 검색어를 기기에 저장해 다시 쓸 수 있게 함. 기술 스택은 SwiftUI, 최소 iOS 18, Swift Testing. 요구사항은 [`ai/work/5/requirements.md`](ai/work/5/requirements.md).

## 2. 데모

작성 예정: 첫 화면 구현 PR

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
| 1 | 최근 검색어 규칙: 앞뒤 공백 제거, 대소문자 무시 중복 제거(표시는 마지막 입력 형태), 최신순, 최대 10개, 개별·전체 삭제, 공백 검색어 무시 | 규칙·저장 완료(#7), 화면은 #8 |
| 2 | 최근 검색어 기기 저장(UserDefaults, 앱 재시작 후 유지) | 저장 완료(#7), 화면은 #8 |

## 5. 아키텍처

Clean Architecture(Repository, UseCase, Presenter)를 로컬 Swift Package `Packages/GithubSearchKit`의 모듈로 나눔. 앱 타깃은 Composition Root(`AppContainer`)로 모듈을 조립만 함.

```mermaid
flowchart TD
  App[GithubSearch 앱 타깃<br/>AppContainer 조립] --> SearchFeature
  App --> SearchResultFeature
  App --> Data
  App --> DomainImpl
  DomainImpl[DomainImpl<br/>UseCase 구현] --> Domain
  SearchFeature[SearchFeature<br/>검색 화면] --> Domain
  SearchFeature --> DesignSystem
  SearchResultFeature[SearchResultFeature<br/>검색 결과 화면, 썸네일, WebView] --> Domain
  SearchResultFeature --> DesignSystem
  Data[Data<br/>Repository 구현, API] --> Domain[Domain<br/>Entity, UseCase·Repository protocol]
  DesignSystem[DesignSystem<br/>디자인 토큰]
```

- 의존 방향: 기능 모듈 → Domain ← Data, DomainImpl → Domain. UseCase 구현(`DomainImpl`)은 앱 타깃만 import함. Domain·DomainImpl은 SwiftUI, URLSession, UserDefaults를 쓰지 않음
- 기능 모듈끼리는 서로 import하지 않고, 화면 사이 연결은 `AppContainer`가 맡음
- 설계 문서: [`ai/work/5/design.md`](ai/work/5/design.md)

## 6. 기술 결정

| # | 결정 | 선택 | 이유 |
|---|---|---|---|
| 1 | 아키텍처 | Clean Architecture(Repository, UseCase, Presenter), protocol과 생성자 주입 | 계층마다 가짜를 넣어 테스트 |
| 2 | 최근 검색어 저장 | UserDefaults(JSON) | 최대 10개 소량 데이터 |
| 3 | WebView | `WKWebView`를 감싸 push | iOS 18 호환, 앱 안 내비게이션 유지 |
| 4 | 썸네일 | `AsyncImage`, `RepoThumbnail` View로 분리 | 나중에 로더·캐시를 바꿔도 행 코드는 그대로 |
| 5 | 결과 표시 | 별도 화면으로 push | 화면별 상태 관리와 테스트 분리 |
| 6 | 모듈화 | 로컬 패키지 하나에 target 6개 | 의존 경계를 컴파일러가 강제 |
| 7 | UseCase 인터페이스·구현 | `Domain`(protocol)과 `DomainImpl`(구현) 분리 | 기능 모듈이 구현체를 import하지 못하게 해 DIP를 컴파일 수준에서 지킴 |

결정별 대안과 버린 이유는 [`ai/work/5/design.md`](ai/work/5/design.md) "결정 기록".

## 7. 테스트와 검증

```sh
scripts/verify.sh
```

빌드(경고 0, 패키지 target 포함) → 시뮬레이터 부팅 → 테스트 실행 → 테스트 번들별 실행 수 확인. CI는 ready PR과 `main` push에서 같은 스크립트를 돌림.

- 테스트 번들: `GithubSearchTests`(앱), `DomainTests`, `DataTests`, `SearchFeatureTests`, `SearchResultFeatureTests`(패키지)
- `DomainTests`: 최근 검색어 규칙(`DefaultRecentSearchUseCase`), 메모리 저장소와 고정 시계로 테스트
- `DataTests`: `UserDefaultsRecentSearchRepository` 저장·복원, 깨진 값 처리(임시 `UserDefaults` 도메인)
- 기능 모듈 번들은 아직 스모크 테스트만 있음

## 8. AI 활용 개발

작성 예정: 하네스 PR 머지 후

## 9. 트레이드오프와 한계

작성 예정: 제출 전 점검

## 10. 문서

- 에이전트 규칙: [CLAUDE.md](CLAUDE.md)
- AI 활용 기록: [ai/audit.md](ai/audit.md)
- 작업 문서: `ai/work/<이슈번호>/`
