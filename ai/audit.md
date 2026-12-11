# Audit Log

## Decision Recorded
**Timestamp**: 2026-12-10T10:01:42Z
**Issue**: #1
**Event**: DECISION_RECORDED
**Decision**: 빈 저장소 첫 커밋 절차를 쓰지 않음. 원격 main에 Initial commit(.gitignore, README.md)이 이미 있어 하네스 브랜치에서 PR로 진행
**Options**: A. 기존 커밋 위에 브랜치로 진행 / B. main 이력을 지우고 첫 커밋부터 다시 / C. main에 하네스 첫 커밋 직접 추가
**Rejected**: B는 강제 push 필요, C는 main 직접 커밋 금지 원칙 위반
**Input Ref**: 없음(저장소 상태로 판단). 이 세션은 hook 등록 전이라 HUMAN_INPUT 항목 없음

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:01:42Z
**Issue**: #1
**Event**: DECISION_RECORDED
**Decision**: UI 프레임워크 SwiftUI, 최소 iOS 18, 테스트 프레임워크 Swift Testing
**Options**: A. SwiftUI·iOS 18 / B. SwiftUI·iOS 17 / C. UIKit·iOS 16, 테스트 Swift Testing / XCTest
**Rejected**: iOS 17은 최신 SwiftUI API 일부 제한, UIKit·iOS 16은 코드량 증가, XCTest는 Xcode 기본 테스트 방식이 아님
**Input Ref**: 채팅 선택지 답변(hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:01:42Z
**Issue**: #1
**Event**: DECISION_RECORDED
**Decision**: CI 러너 self-hosted macOS
**Options**: A. GitHub 호스팅 macOS / B. self-hosted macOS
**Rejected**: GitHub 호스팅 macOS는 공개 저장소에서 보안상 유리하나 사람이 self-hosted를 선택. 공개 저장소이므로 fork PR 워크플로 승인 설정 필요
**Input Ref**: 채팅 선택지 답변(hook 등록 전이라 HUMAN_INPUT 없음)

---

## Gate Result
**Timestamp**: 2026-12-10T10:01:42Z
**Issue**: #1
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: scripts/verify.sh 종료 0, 빌드 6초·부팅 7초·테스트 22초, GithubSearchTests 실행 1개 통과 1개, 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T10:08:28Z
**Issue**: #1
**Event**: GATE_RESULT
**Gate**: G4
**Result**: fail
**Evidence**: CI run 48520732610, 러너 Mac에 iPhone 18 Pro 시뮬레이터가 없어 build-for-testing이 destination 매칭 실패(종료 70). verify.sh를 기기 선택 후 빌드로 고치고 로컬 G4 재통과(GithubSearchTests 실행 1개 통과 1개)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:09:45Z
**Issue**: #1
**Event**: DECISION_RECORDED
**Decision**: CI DEST를 iPhone 17 Pro·OS=latest로 지정, 로컬 기본값 iPhone 18 Pro는 유지
**Options**: A. CI env에 DEST 지정 / B. verify.sh 기본값을 iPhone 17 Pro로 변경 / C. 러너 Mac에 iOS 27 런타임 설치
**Rejected**: B는 로컬 Xcode 27 환경의 검증 기기까지 바뀜, C는 러너 Mac 작업이 필요해 즉시 적용 불가
**Input Ref**: CI run 48521879661의 시뮬레이터 목록, 채팅 답변 "커밋·push 진행"(hook 등록 전이라 HUMAN_INPUT 없음)

---

## Gate Result
**Timestamp**: 2026-12-10T10:13:25Z
**Issue**: #1
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #2 CI run 48522099137 통과, PR 5개 섹션·도식, assignee·harness 라벨 일치, 사람 승인 후 squash 머지(12c82a8). 머지 뒤 main 브랜치 보호 적용(verify 필수, strict, 선형 이력, 관리자 포함, 강제 push·삭제 금지)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:13:25Z
**Issue**: #3
**Event**: DECISION_RECORDED
**Decision**: BOOTSTRAP.md 삭제 전 지시서 8장 대응 표 15행을 생성 파일에서 확인하고 삭제
**Options**: A. 지금 삭제 / B. 첫 기능 작업 뒤 삭제 / C. docs 폴더로 옮겨 보존
**Rejected**: B는 지시서와 생성 파일이 어긋날 위험이 이어짐, C는 지시서가 규칙처럼 읽혀 혼동, 이력은 #1·#2에 남음
**Input Ref**: 채팅 답변 "삭제 PR 진행"(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:37:34Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: 검색은 키보드 search 버튼으로 실행, 입력 중에는 자동완성만
**Options**: A. 제출 시 검색 / B. 디바운스 자동 검색 / C. 둘 다
**Rejected**: B는 API 제한과 저장 시점 모호, C는 기한 대비 복잡
**Input Ref**: Q1 (질문지 파일 답변, 이 세션은 hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:37:34Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: 최근 검색어 중복은 앞뒤 공백 제거·대소문자 무시로 판정, 표시는 마지막 입력 형태
**Options**: A. 공백 제거·대소문자 무시 / B. 대소문자 구분 / C. 중복 허용
**Rejected**: B는 같은 결과가 따로 쌓임, C는 목록이 중복으로 채워짐
**Input Ref**: Q2 (질문지 파일 답변, 이 세션은 hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:37:34Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: GitHub API는 비인증 호출, 403·429면 제한 안내와 다시 시도
**Options**: A. 비인증 + 안내 / B. 선택적 토큰 / C. 토큰 필수
**Rejected**: B는 설정 단계 증가, C는 평가자가 토큰 없이 실행 불가
**Input Ref**: Q3 (질문지 파일 답변, 이 세션은 hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:37:34Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: 디자인은 색·radius·간격 토큰만 적용, 폰트는 시스템 폰트
**Options**: A. 토큰 + 시스템 폰트 / B. Pretendard 번들 / C. 시스템 기본
**Rejected**: B는 폰트 파일·라이선스·Dynamic Type 작업 증가, C는 예시 화면 강조색과 다름
**Input Ref**: Q4 (질문지 파일 답변, 이 세션은 hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T10:37:34Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: 기본 요구사항 먼저, 이후 다음 페이지(X3·X4) → 자동완성(X1·X2)
**Options**: A. 기본 → 페이지 → 자동완성 / B. 기본 → 자동완성 → 페이지 / C. 기본만
**Rejected**: B는 결과가 30개에서 끊길 수 있음, C는 예시 화면 기능 누락
**Input Ref**: Q5 (질문지 파일 답변, 이 세션은 hook 등록 전이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:00:55Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D1 아키텍처를 Clean Architecture(Repository, UseCase, Presenter, protocol과 생성자 주입)로 정함
**Options**: A. Clean Architecture / B. @Observable ViewModel 하나 + protocol 두 개(처음 추천) / C. TCA
**Rejected**: B는 업무 규칙과 화면 상태가 한 타입에 섞임, C는 외부 의존성과 학습 비용. 하네스의 "위임만 하는 계층 금지" 원칙은 UseCase마다 규칙을 두는 방식으로 지킴
**Input Ref**: design.md 코멘트와 채팅 "코멘트 반영해서 design.md 다시 구성해줘"(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:06:02Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D2 최근 검색어 저장은 UserDefaults에 JSON
**Options**: A. UserDefaults JSON / B. SwiftData / C. 파일 JSON
**Rejected**: B는 10개 목록에 설정이 과함, C는 입출력 코드 증가
**Input Ref**: design.md "사람의 선택" 기입(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:06:02Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D3 WebView는 WKWebView를 UIViewRepresentable로 감싸 push
**Options**: A. WKWebView / B. SFSafariViewController / C. SwiftUI WebView
**Rejected**: B는 WebView 요구사항 해석이 갈림, C는 iOS 26 이상
**Input Ref**: design.md "사람의 선택" 기입(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:06:02Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D4 썸네일은 AsyncImage, 이미지 로딩을 RepoThumbnail View로 분리해 이후 커스텀 로더·캐시로 교체 가능하게 함
**Options**: A. AsyncImage / B. 직접 만든 로더와 NSCache / C. Kingfisher
**Rejected**: B는 지금 단계에 코드 증가, C는 외부 의존성
**Input Ref**: design.md "사람의 선택" 기입(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:06:02Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D5 검색 결과는 별도 화면(SearchResultView, SearchResultPresenter)으로 push
**Options**: A. 한 화면 안 상태 전환(처음 추천) / B. 별도 화면 push / C. 시트
**Rejected**: A는 한 View에 상태 분기가 몰림, C는 검색 흐름이 끊김. B의 한계(결과 화면에서 검색어 수정 시 뒤로 가야 함)는 받아들임
**Input Ref**: design.md "사람의 선택" 기입(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:09:21Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D6 Swift Package 단위 모듈화(계층·기능별 target: Domain, Data, DesignSystem, SearchFeature, SearchResultFeature). 패키지 개수(하나 또는 여럿)는 G1에서 확인
**Options**: A. 로컬 패키지 하나 + target 5개 / B. 패키지 5개 / C. 앱 타깃 폴더 구분
**Rejected**: C는 의존 경계를 컴파일러가 막지 않음. A와 B 중 선택은 G1 대기
**Input Ref**: design.md 코멘트(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Gate Result
**Timestamp**: 2026-12-10T11:10:12Z
**Issue**: #5
**Event**: GATE_RESULT
**Gate**: G1
**Result**: pass
**Evidence**: 사람 승인(채팅 "G1 승인"). 이슈 #5, 수용 기준 20개 판정 가능, 질문지 열린 질문 0, design.md에 구조도·화면 흐름·모듈 구성·구성 요소 16개·테스트 대체 지점 7개, 결정 D1~D6 사람 선택 기록, 수용 기준별 담당 구성 요소 있음

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:10:12Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: D6 패키지 하나(GithubSearchKit)에 target 5개, 하네스 변경은 첫 harness 하위 이슈로 먼저 머지
**Options**: A. 패키지 하나 + target 5개 / B. 패키지 5개 / C. 앱 타깃 폴더 구분
**Rejected**: B는 등록·Package.swift 관리가 5배, C는 경계를 컴파일러가 막지 않음
**Input Ref**: 채팅 "G1 승인"(hook 등록 전 세션이라 HUMAN_INPUT 없음)

---

## Gate Result
**Timestamp**: 2026-12-10T11:13:24Z
**Issue**: #5
**Event**: GATE_RESULT
**Gate**: G2
**Result**: pass
**Evidence**: 사람 승인(채팅 "승인·발행"). G1 통과, plan.md에 하위 이슈 8개·수용 기준 연결·이슈별 테스트 목록·순서와 의존·예상 규모(모두 400줄 이하)

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:14:05Z
**Issue**: #5
**Event**: DECISION_RECORDED
**Decision**: 하위 이슈 #6~#13 발행(I1~I8), #5 본문에 하위 이슈 목록 추가
**Options**: 승인·발행 / 수정 요청
**Rejected**: 수정 요청
**Input Ref**: 채팅 "승인·발행"

---

## Gate Result
**Timestamp**: 2026-12-10T11:18:56Z
**Issue**: 6
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: scripts/verify.sh 종료 0, 번들 5개(GithubSearchTests, DomainTests, DataTests, SearchFeatureTests, SearchResultFeatureTests) 각 1개 실행·통과, 경고 0. Red: 스모크 테스트가 cannot find DomainModule 등으로 먼저 실패. 패키지 경고 검사: Domain에 미사용 변수를 넣으면 빌드 실패(종료 65) 확인 후 원복

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:19:16Z
**Issue**: 6
**Event**: DECISION_RECORDED
**Decision**: SearchFeature와 SearchResultFeature를 별도 모듈로 유지, 모듈 간 연결은 Composition Root(AppContainer)가 담당
**Options**: 기능 모듈 2개 분리 / SearchFeature 하나로 통합(Presenter·View만 분리)
**Rejected**: 통합안. 단기 구현 효율보다 컴파일 수준 의존성 제어, 독립 테스트 환경, 확장성을 우선함
**Input Ref**: 채팅 "현재 과제 규모에서는 모듈 분리에 따른 비용이 더 클 수 있으나…"

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:19:29Z
**Issue**: 6
**Event**: DECISION_RECORDED
**Decision**: 자체 리뷰 지적 처리. 스모크 테스트가 상수 비교뿐인 점은 골격 단계 허용, 실제 코드가 들어오는 이슈에서 표지 파일과 함께 지우도록 plan.md에 적음. Package.swift 의존 방향 검사 CI 스텝 제안은 범위 밖으로 기각. Data 모듈 이름과 Foundation.Data 충돌 우려는 사람 결정 대기
**Options**: 반영 / 기각 / 사람에게 질문
**Rejected**: CI 의존 검사 스텝(하네스 범위 확장)
**Input Ref**: review-lens 자체 리뷰

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:20:07Z
**Issue**: 6
**Event**: DECISION_RECORDED
**Decision**: Data 모듈 이름 유지, 모듈 이름 한정(Data.<타입>)을 쓰지 않는 규칙을 design.md에 적음
**Options**: DataLayer로 변경 / Data 유지
**Rejected**: DataLayer로 변경
**Input Ref**: 채팅 "Data 유지"

---

## Gate Result
**Timestamp**: 2026-12-10T11:23:32Z
**Issue**: 6
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #14 CI verify 녹색(번들 5개 각 1개 실행·통과), PR 5개 섹션·도식, PR·이슈 assignee와 harness 라벨 일치, 이슈 완료 기준 2개 체크, UI 변경 없음, README 10개 섹션 유지, 파일 15개·약 160줄, 사람 승인(채팅 "진행")

---

## Gate Result
**Timestamp**: 2026-12-10T11:25:32Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: scripts/verify.sh 종료 0, 테스트 13개 실행·통과(DomainTests 7, DataTests 3, 나머지 번들 각 1), 경고 0. Red: RecentSearch·UserDefaultsRecentSearchRepository 미정의로 테스트 빌드 실패 확인 후 구현

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:26:36Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: 자체 리뷰 지적 처리. 테스트 보강 3건(10개 가득 찬 상태 재기록, 3개 중 가운데 삭제·대소문자 무시 삭제, 기존 목록이 있을 때 공백 입력) 반영. 기기 시계 역행 시 새 검색이 맨 위에 오지 않는 지적은 기각
**Options**: 반영 / 기각
**Rejected**: 시계 역행 보정. S3이 순서를 검색 시각 최신순으로 정하고, 사용자가 기기 시간을 되돌리는 경우는 범위 밖. Sendable 미지정 참고 의견은 Presenter 구현(#8)에서 확인
**Input Ref**: review-lens 자체 리뷰

---

## Gate Result
**Timestamp**: 2026-12-10T11:26:36Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 리뷰 반영 후 scripts/verify.sh 종료 0, 테스트 16개 실행·통과(DomainTests 10, DataTests 3), 경고 0

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:31:08Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: Q6 B안. Domain을 DomainInterface(Entity, Repository·UseCase protocol, 오류)와 Domain(UseCase 구현)으로 분리. Data와 기능 모듈은 DomainInterface만 의존, 앱 타깃만 Domain import
**Options**: A. 현행 유지+규칙 / B. 인터페이스·구현 모듈 분리 / C. UseCase마다 모듈 쌍
**Rejected**: A는 DIP를 컴파일러가 강제하지 못함, C는 과제 규모에 과함
**Input Ref**: Q6, 채팅 "B안(분리)"

---

## Gate Result
**Timestamp**: 2026-12-10T11:32:35Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G1
**Result**: pass
**Evidence**: 구조 변경(D7, DomainInterface/Domain 분리) 후 재승인(채팅 "G1 승인"). design.md 구조도·모듈 구성·구성 요소 표·D7 갱신, questions.md Q6 resolved

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:37:39Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: 모듈 이름 변경(인터페이스 DomainInterface→Domain, 구현 Domain→DomainImpl), RepoThumbnail을 DesignSystem에서 SearchResultFeature로 옮김. 테스트 target 이름 DomainTests는 하네스 변경을 피하려고 유지
**Options**: 설계 문서 코멘트 반영
**Rejected**: 없음
**Input Ref**: design.md 코멘트 2건, 채팅 "코멘트 완료"

---

## Gate Result
**Timestamp**: 2026-12-10T11:37:39Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 모듈 이름 변경 후 scripts/verify.sh 종료 0, 테스트 16개 실행·통과, 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T11:38:14Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G1
**Result**: pass
**Evidence**: 모듈 이름 변경(Domain/DomainImpl)과 RepoThumbnail 위치 변경 반영 설계 재승인(채팅 "승인·커밋")

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:39:31Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: PR 파일 수 상한(15개) 예외 허용. 16개 중 4개는 계획된 골격 파일 삭제
**Options**: 예외로 진행 / 이슈 나누기
**Rejected**: 이슈 나누기(커밋 재분할 비용)
**Input Ref**: 채팅 "예외로 진행"

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:49:47Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: 머지 전 셀프리뷰 지적 4건 중 1(읽기 쪽 10개 제한 테스트)·2(개별 삭제 저장 반영 단언) 반영, 3(Sendable)은 #8로 미룸, 4(동률 정렬)는 기각 제안. PR에 코멘트로 남김
**Options**: 1·2 반영 / 반영 없이 머지
**Rejected**: 반영 없이 머지
**Input Ref**: 채팅 "코멘트 남겨주고 1, 2번 반영 후 코멘트 답글"

---

## Gate Result
**Timestamp**: 2026-12-10T11:49:47Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 리뷰 반영 후 scripts/verify.sh 종료 0, 테스트 17개 실행·통과, 경고 0. 변이 검사: recentSearches의 prefix 제거 시 listsAtMostTenEvenWhenMoreAreStored 실패 확인 후 원복

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:51:29Z
**Issue**: 7
**Event**: DECISION_RECORDED
**Decision**: 셀프리뷰 3(Sendable)은 Swift 6 언어 모드 유지 상태에서 #8 Presenter 구현 때 채택, 4(동률 정렬)는 발생 가능성이 매우 낮아 별도 처리 없이 트레이드오프 수용
**Options**: Swift 6 유지·#8에서 Sendable / Swift 5 모드 전환
**Rejected**: Swift 5 모드 전환
**Input Ref**: 채팅 "3. 현재 기준이 Swift 5 기준으로…", 질문 답 "Swift 6 유지, #8에서 Sendable"

---

## Gate Result
**Timestamp**: 2026-12-10T11:52:41Z
**Issue**: 7
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #15 CI verify 녹색(테스트 17개), PR 5개 섹션·도식, assignee·feature 라벨 일치, 완료 기준 중 테스트 항목 체크(수용 기준 항목은 화면 확인이 필요해 #8로 미룸, PR 본문에 이유), UI 변경 없음, README 10개 섹션 유지, 파일 16개(사람 예외 승인), 셀프리뷰 코멘트 4건 처리, 사람 승인

---

## Decision Recorded
**Timestamp**: 2026-12-10T11:58:38Z
**Issue**: 8
**Event**: DECISION_RECORDED
**Decision**: 기본 .searchable 대신 커스텀 SearchBar를 화면 상단(큰 제목 아래 List 첫 행)에 둠. SearchBar는 DesignSystem이 아닌 SearchFeature 모듈 내부 타입으로 작성. 변경 파일 20개로 크기 상한(15) 초과를 예외로 허용
**Options**: SearchFeature에 작성 / 화면 상단 고정 / 둘 다; 예외 진행 / Sendable 이슈 분리
**Rejected**: SearchBar를 DesignSystem에 둠, Sendable 이슈 분리
**Input Ref**: 채팅 "검색바를 커스터마이징하여 상단에 표시되도록 구현해줘", "커스텀 컴포넌트는 상단에 작성"(질문 답: 상위 모듈 SearchFeature로), "예외로 진행"

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:04:11Z
**Issue**: 8
**Event**: DECISION_RECORDED
**Decision**: 패키지별 OCP를 고려해 접근 제어자를 최소 범위로 설정. 앱 타깃이 쓰는 API만 public, 패키지 target 사이에서만 쓰는 DesignTokens와 테스트용 storageKey는 package, 모듈 내부(SearchRoute, Presenter 상태·동작)는 internal, 구현 상수는 private. 쓰지 않던 key 인자 제거
**Options**: 사람 지시
**Rejected**: 없음
**Input Ref**: 채팅 "패키지별 개방-폐쇄 원칙(OCP)을 고려하고, 외부에 필요한 API만 노출하도록 접근 제어자(public, package, internal, private)를 최소 범위로 설정할 것."

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:11:01Z
**Issue**: 8
**Event**: DECISION_RECORDED
**Decision**: 전체삭제는 확인 팝업(alert, 취소·삭제)을 거친 뒤에만 실행. 확인 상태는 Presenter(isDeleteAllConfirmationPresented, requestDeleteAll, confirmDeleteAll)가 가져 테스트로 검증
**Options**: 사람 지시
**Rejected**: 없음
**Input Ref**: 채팅 "전체삭제 할 때, 확인 팝업 필요"

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:12:17Z
**Issue**: 8
**Event**: DECISION_RECORDED
**Decision**: 확인 팝업 버튼 색을 취소=secondary(muted), 삭제=primary로 구성. 시스템 alert는 버튼별 tint를 무시해 SearchFeature 내부 커스텀 ConfirmDialog로 교체하고 Presenter에 cancelDeleteAll 추가
**Options**: 사람 지시
**Rejected**: 시스템 alert 유지(버튼별 색 지정 불가)
**Input Ref**: 채팅 "취소버튼 색상은 secondary로 삭제는 primary로 색상 구성"

---

## Gate Result
**Timestamp**: 2026-12-10T12:14:39Z
**Issue**: 8
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #16 CI verify 녹색(테스트 24개, 최신 head), PR 5개 섹션·도식·스크린샷 4장, assignee·feature 라벨 일치, #8 완료 기준 체크(스크린샷 경로는 ai/work/8/evidence, PR에 명시), #7 수용 기준(S5~S7 화면 확인) 체크, README 10개 섹션 유지, 파일 수 상한 초과는 사람 예외 승인, 사람 승인

---

## Gate Result
**Timestamp**: 2026-12-10T12:16:30Z
**Issue**: 9
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 RepoSearchPage·RepoSearchError·RepoSearchRepository 미정의로 컴파일 실패, Green 후 scripts/verify.sh 32개 실행·통과(DataTests 9, DomainTests 13), 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T12:19:29Z
**Issue**: 9
**Event**: GATE_RESULT
**Gate**: 셀프리뷰(머지 전, 사람 지시)
**Result**: pass
**Evidence**: review-lens 지적 5건 → review-refuter 반증. 생존 2건(취소가 .network로 변환: #10 소비처 처리 대상 35, avatar_url null·필수 필드 누락 테스트 공백 40), 반증 3건(422 .network는 plan.md 명세, 강제 언래핑 실패 불가, 스텁 정적 상태는 .serialized 단일 스위트). 반영 여부는 사람 확인 대기

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:23:45Z
**Issue**: 9
**Event**: DECISION_RECORDED
**Decision**: PR #17 리뷰 지적 1(취소를 RepoSearchError.cancelled로 구분), 2(avatar_url null·items 누락 테스트), 4(URL 조립 강제 언래핑 제거) 반영
**Options**: 2번만, 1·2번, 1·2·4번
**Rejected**: 422 별도 오류(계획 명세), 스텁 상태 분리(단일 직렬 스위트)
**Input Ref**: 채팅 "1,2, 4 반영해줘"

---

## Gate Result
**Timestamp**: 2026-12-10T12:23:45Z
**Issue**: 9
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 RepoSearchError.cancelled 미정의로 컴파일 실패(null·items 누락 테스트는 회귀 방지용으로 처음부터 통과), Green 후 scripts/verify.sh 35개 실행·통과(DataTests 12), 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T12:25:45Z
**Issue**: 9
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #17 CI verify 녹색(최신 head, 테스트 35개), PR 5개 섹션·도식, assignee·feature 라벨 일치, #9 완료 기준 체크, UI 변경 없음, README 10개 섹션 유지, 크기 상한 이하, 머지 전 셀프리뷰 지적 1·2·4 반영과 답글, 사람 승인. unverified: 실제 GitHub API 호출(#10에서 확인)

---

## Gate Result
**Timestamp**: 2026-12-10T12:28:45Z
**Issue**: 10
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 SearchResultPresenter 미정의로 컴파일 실패, Green 후 scripts/verify.sh 41개 실행·통과(SearchResultFeatureTests 7), 경고 0. 시뮬레이터: 실제 API로 결과 목록·결과 수(453,001개 저장소)·결과 없음 확인. 오류 화면은 요청 제한 재현 실패로 unverified

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:29:27Z
**Issue**: 10
**Event**: DECISION_RECORDED
**Decision**: pr skill에 머지 전 셀프리뷰(reviewer·refuter) → 생존 지적 PR 코멘트 → 사람 검토·반영·답글 → 머지 확인 단계를 추가하고 CLAUDE.md 흐름·G6에 반영. #10 PR에 chore 커밋으로 포함
**Options**: 별도 harness 이슈 먼저, #10 PR에 포함, #10 머지 후 진행
**Rejected**: 별도 harness 이슈(사람 선택으로 이슈 하나=의도 하나 예외)
**Input Ref**: 채팅 "PR squash 머지전에 셀프리뷰 진행 후 코멘트, 하네스 수정 필요", 질문 답변 "#10 PR에 함께 포함"

---

## Gate Result
**Timestamp**: 2026-12-10T12:33:21Z
**Issue**: 10
**Event**: GATE_RESULT
**Gate**: G6 머지 전 셀프리뷰
**Result**: pass
**Evidence**: PR #18 CI verify 녹색. review-lens 지적 7건 → review-refuter 반증. 생존 4건(pr skill 12단계 reset 순서 65, 9단계 CI 실패 복구 절차 누락 45, Presenter 테스트 공백 30, View init마다 Presenter 생성 20), 기각 3건(audit 뒤 GATE_RESULT 기록은 기존 구조, retry 중 취소는 재진입 시 다시 불러옴, View 매핑은 design.md상 수동 확인 대상). 코멘트 게시는 사람 확인 대기

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:34:46Z
**Issue**: 10
**Event**: DECISION_RECORDED
**Decision**: 결과 목록 로딩 표시를 ProgressView에서 스켈레톤 목록(RepoRow 자리표시 10행, redacted, 동작 줄이기 설정 시 깜빡임 끔)으로 교체
**Options**: 사람 지시
**Rejected**: ProgressView 유지
**Input Ref**: 채팅 "리스트에 스켈레톤 UI 적용"

---

## Gate Result
**Timestamp**: 2026-12-10T12:34:46Z
**Issue**: 10
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: View 변경이라 새 단위 테스트 없음(design.md: View는 수동 확인). scripts/verify.sh 41개 실행·통과, 경고 0. 시뮬레이터에서 kotlin 검색 직후 스켈레톤 표시 확인(ai/work/10/evidence/result-skeleton.png)

---

## Decision Recorded
**Timestamp**: 2026-12-10T12:40:26Z
**Issue**: 10
**Event**: DECISION_RECORDED
**Decision**: PR #18 셀프리뷰 지적 1(pr skill 12단계 reset 순서), 2(9단계 CI 실패 복구 절차), 3(load 재진입 테스트) 반영. 4(View init마다 Presenter 생성)는 유지
**Options**: 1·2·3 반영, 전부 반영
**Rejected**: 지적 4 반영(메모리 사용량과 테스트 복잡도 증가 대비 이득이 작아 기존 유지가 합리적인 트레이드오프라는 사람 판단)
**Input Ref**: 채팅 "1,2,3 반영 / 4. 메모리 사용량 및 테스트 복잡도 증가 때문에 기존을 유지하는것이 합리적인 트레이드오프라고 판단"

---

## Gate Result
**Timestamp**: 2026-12-10T12:40:26Z
**Issue**: 10
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 추가 테스트 3개(인자 포함 4건)는 기존 동작을 고정하는 회귀 방지용이라 처음부터 통과(Red 없음). scripts/verify.sh 44개 실행·통과, 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T12:42:04Z
**Issue**: 10
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #18 CI verify 녹색(최신 head, 테스트 44개), PR 5개 섹션·도식·스크린샷 3장, assignee·feature 라벨 일치, 머지 전 셀프리뷰 코멘트 4건(1·2·3 반영, 4 사람 판단으로 유지)과 답글, README 10개 섹션 유지, 크기 상한 이하, 사람 승인. unverified: 오류 화면(요청 제한·일반 오류, 다시 시도) 수동 확인, #10 완료 기준 1·3 미체크

---

## Gate Result
**Timestamp**: 2026-12-10T12:44:05Z
**Issue**: 11
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 SearchResultPresenter.select·selectedRepo 미정의로 컴파일 실패, Green 후 scripts/verify.sh 45개 실행·통과, 경고 0. 시뮬레이터: 스크롤한 목록에서 SwiftMessages 선택 → WebView로 저장소 페이지 표시, 뒤로 가면 스크롤 위치 유지(ai/work/11/evidence)

---

## Gate Result
**Timestamp**: 2026-12-10T12:46:52Z
**Issue**: 11
**Event**: GATE_RESULT
**Gate**: G6 머지 전 셀프리뷰
**Result**: pass
**Evidence**: PR #19 CI verify 녹색. review-lens 지적 4건(모두 nit) → review-refuter 반증. 생존 1건(selectedRepo 테스트가 대입만 확인, 뒤로 가기·재선택 미검증 60), 기각 3건(행 Button 틴트: 템플릿 이미지 없음, updateUIView 비어 있음: 항목마다 새 WebView 생성, selectedRepo setter: 바인딩에 필요). 코멘트 게시는 사람 확인 대기

---

## Gate Result
**Timestamp**: 2026-12-10T12:49:31Z
**Issue**: 11
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 리뷰 지적(선택 테스트 대입만 확인) 반영 후 scripts/verify.sh 46개 실행·통과, 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T13:10:03Z
**Issue**: 12
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 DefaultSearchReposUseCase가 새 요구사항 searchNextPage를 구현하지 않아 컴파일 실패. Green 후 scripts/verify.sh 55개 실행·통과(DomainTests 17, SearchResultFeatureTests 17), 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T13:11:02Z
**Issue**: 12
**Event**: GATE_RESULT
**Gate**: 수동 확인
**Result**: pass
**Evidence**: 시뮬레이터에서 "Swift" 결과를 끝까지 스크롤하자 다음 페이지가 이어 붙고 목록 끝에 로딩 표시가 보임(ai/work/12/evidence/next-page-loading.png, next-page-appended.png)

---

## Gate Result
**Timestamp**: 2026-12-10T13:13:44Z
**Issue**: 12
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 사람 요청으로 다음 페이지 로딩 표시를 ProgressView에서 스켈레톤 행 3개로 교체. scripts/verify.sh 55개 실행·통과, 경고 0. 시뮬레이터에서 목록 끝 스켈레톤 표시 후 실제 행으로 바뀜(ai/work/12/evidence/next-page-loading.png 교체)

---

## Gate Result
**Timestamp**: 2026-12-10T13:17:35Z
**Issue**: 12
**Event**: GATE_RESULT
**Gate**: G6 머지 전 셀프리뷰
**Result**: pass
**Evidence**: PR #20 CI verify 녹색. review-lens 지적 8건 → review-refuter 반증. 생존 5건(스켈레톤 접근성 라벨 행마다 반복 60, refactor 커밋에 동작 변화 섞임 65, 다음 페이지 실패 후 재시도 경로 없음 45, 페이지 간 중복 미제거 30, 테스트 대기 루프 무한 대기 가능 25), 기각 3건(isLoadingNextPage 경합, firstIndex 비용, 짧은 페이지 뒤 빈 요청 1회). 코멘트 게시는 사람 확인 대기

---

## Decision Recorded
**Timestamp**: 2026-12-10T13:22:21Z
**Issue**: 12
**Event**: DECISION_RECORDED
**Decision**: PR #20 셀프리뷰 지적 1(refactor 커밋 동작 변화)·2(스켈레톤 접근성 문구 반복) 반영, 3은 다음 페이지 오류 시 같은 요청을 다시 하는 재시도 버튼 추가로 반영, 4(페이지 간 중복 미제거)·5(테스트 대기 루프 무한 대기)는 트레이드오프로 수용
**Options**: 지적별 반영/미반영
**Rejected**: 4 중복 제거(발생 가능성 낮고 요구사항 범위 밖), 5 대기 상한(발생 가능성과 개선 비용 고려)
**Input Ref**: PR #20 리뷰 코멘트 5건, HUMAN_INPUT 2026-12-10T13:22:21Z

---

## Gate Result
**Timestamp**: 2026-12-10T13:23:42Z
**Issue**: 12
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 리뷰 지적 1·2(스켈레톤 동작 복원, 접근성 문구 하나) 반영, 지적 3은 Red(nextPageState·retryNextPage 미정의 컴파일 실패) 확인 뒤 재시도 버튼 구현. scripts/verify.sh 58개 실행·통과, 경고 0. 재시도 버튼 화면은 시뮬레이터에서 다음 페이지 실패를 재현하지 못해 unverified

---

## Gate Result
**Timestamp**: 2026-12-10T13:29:51Z
**Issue**: 13
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red는 DefaultRecentSearchUseCase가 새 요구사항 suggestions(for:)를 구현하지 않아 컴파일 실패. Green 후 scripts/verify.sh 63개 실행·통과(DomainTests 19, SearchFeatureTests 11), 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T13:30:16Z
**Issue**: 13
**Event**: GATE_RESULT
**Gate**: 수동 확인
**Result**: pass
**Evidence**: 시뮬레이터에서 "sw" 입력 시 최근 검색어 Swift·Swif가 날짜(12. 10.)와 함께 자동완성으로 보이고, 입력을 지우면 최근 검색어 목록으로 돌아감(ai/work/13/evidence/autocomplete.png)

---

## Gate Result
**Timestamp**: 2026-12-10T13:47:09Z
**Issue**: 13
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: 리뷰 지적(날짜 테스트가 시간대 주입을 검증하지 못함) 반영. 테스트를 서울·UTC 두 시간대로 바꾸고, dateFormatter.timeZone 설정을 지우면 UTC 경우가 실패함을 확인한 뒤 되돌림. scripts/verify.sh 63개 실행·통과, 경고 0

---

## Gate Result
**Timestamp**: 2026-12-10T13:56:03Z
**Issue**: 22
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: scripts/verify.sh 63개 실행·통과, 경고 0. View 동작만 바꿔 새 단위 테스트 없음

---

## Gate Result
**Timestamp**: 2026-12-10T13:56:03Z
**Issue**: 22
**Event**: GATE_RESULT
**Gate**: 수동 확인
**Result**: pass
**Evidence**: 시뮬레이터에서 지우기(✕) 뒤 포커스 유지·이어 입력, 최근 검색어 행 오른쪽 빈 영역 탭으로 검색 결과 이동, WebView 로딩 중 ProgressView 표시 후 사라짐 확인(ai/work/22/evidence/)

---

## Gate Result
**Timestamp**: 2026-12-10T14:00:17Z
**Issue**: 22
**Event**: GATE_RESULT
**Gate**: 수동 확인
**Result**: pass
**Evidence**: 전체삭제 확인을 시스템 alert로 교체. scripts/verify.sh 63개 통과·경고 0. 시뮬레이터에서 alert 표시, 취소 시 목록 유지, 삭제 시 목록 비움 확인(ai/work/22/evidence/delete-all-alert.png)

---

## Gate Result
**Timestamp**: 2026-12-10T14:03:35Z
**Issue**: 22
**Event**: GATE_RESULT
**Gate**: 수동 확인
**Result**: pass
**Evidence**: 사람 요청으로 WebView 로딩 표시를 spinner에서 상단 진행 막대(estimatedProgress)로 변경. scripts/verify.sh 63개 통과·경고 0. 시뮬레이터에서 막대가 차오르다 로딩이 끝나면 사라짐 확인(ai/work/22/evidence/webview-loading.png)

---

## Gate Result
**Timestamp**: 2026-12-10T14:11:49Z
**Issue**: 22
**Event**: GATE_RESULT
**Gate**: G4, 수동 확인
**Result**: pass
**Evidence**: 셀프리뷰 지적 2건 반영(KVO .initial 제거, 로딩 시작 시 progress 0으로 초기화). scripts/verify.sh 63개 통과·경고 0. 시뮬레이터에서 첫 로딩 시 막대가 깜빡임 없이 차오르고, 페이지 안 링크 이동 시 막대가 0부터 다시 차오름 확인

---

## Decision Recorded
**Timestamp**: 2026-12-10T14:22:32Z
**Issue**: 24
**Event**: DECISION_RECORDED
**Decision**: SearchResultFeature를 SearchFeature로 통합해 검색과 검색 결과를 단일 Feature에서 관리(이전 결정 "두 기능 모듈 분리 유지"를 대체)
**Options**: A DesignSystem으로 SearchBar 이동, B 결과 화면에 SearchBar 복제, C 새 공통 UI 모듈, X 기능 모듈 통합
**Rejected**: A, B, C
**Input Ref**: #25 Q1(사람 답변 X)

---

## Gate Result
**Timestamp**: 2026-12-10T14:23:46Z
**Issue**: 24
**Event**: GATE_RESULT
**Gate**: G4, 수동 확인
**Result**: pass
**Evidence**: scripts/verify.sh 번들 4개(GithubSearchTests 1, DomainTests, DataTests, SearchFeatureTests 31) 63개 통과·경고 0. 시뮬레이터에서 최근 검색어 선택 → 결과 목록 → 저장소 WebView 흐름이 통합 전과 같음 확인

---

## Gate Result
**Timestamp**: 2026-12-10T14:27:29Z
**Issue**: 24
**Event**: GATE_RESULT
**Gate**: 셀프리뷰 반영
**Result**: pass
**Evidence**: PR #26 셀프리뷰 지적 2건(design.md 화면 이동 설명, 구조도·구성 요소 표의 SearchResultFeature)을 문서에 반영, 반증된 1건(기능 모듈 import 금지 규칙)은 유지. CI verify 통과

---

## Decision Recorded
**Timestamp**: 2026-12-10T14:58:00Z
**Issue**: 25
**Event**: DECISION_RECORDED
**Decision**: Q2 결과 화면 재검색도 최근 검색어에 저장(A), Q3 결과 화면은 제목 없이 검색바만(A)
**Options**: Q2 A 저장 / B 저장 안 함 / C 앱 조립 코드에서 저장, Q3 A 검색바만 / B 제목+검색바 / C 내비게이션 바 가운데
**Rejected**: Q2 B·C, Q3 B·C
**Input Ref**: Q2, Q3

---

## Gate Result
**Timestamp**: 2026-12-10T14:59:06Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G4 Red
**Result**: pass
**Evidence**: 새 테스트(재검색 결과 교체·공백 무시·최근 검색어 기록·늦은 이전 응답 무시·편집 취소·검색 화면 refresh)가 SearchResultPresenter의 recentSearchUseCase·query·search·cancelEditing과 SearchPresenter.refresh 미정의로 컴파일 실패

---

## Gate Result
**Timestamp**: 2026-12-10T15:01:47Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G4 Green
**Result**: pass
**Evidence**: verify.sh 빌드 경고 0, 71개 실행·통과(SearchFeatureTests 39). 시뮬레이터 수동 확인: 결과 화면 검색바로 combine→alamofire 재검색 시 화면 전환 없이 갱신, 뒤로 가면 최근 검색어에 alamofire 반영, 편집 중 취소 시 현재 검색어 복원. 증거 ai/work/25/evidence/

---

## Decision Recorded
**Timestamp**: 2026-12-10T15:07:31Z
**Issue**: 25
**Event**: DECISION_RECORDED
**Decision**: Q4 A(#25 범위를 넓혀 이 브랜치에서 단일 검색 화면으로 재구현), Q5 A(포커스 중 입력 있고 자동완성 있으면 자동완성, 입력 비면 최근 검색어, 포커스 없으면 검색 뒤 결과·검색 전 최근 검색어, 취소는 포커스만 풀고 직전 결과로), Q6 A(SearchPresenter가 SearchResultPresenter를 자식으로 소유)
**Options**: Q4 A/B/C, Q5 A/B/C, Q6 A/B/C
**Rejected**: Q4 B(별도 이슈), C(새 이슈로 재시작); Q5 B(포커스 무관 자동완성), C(overlay 드롭다운); Q6 B(Presenter 합치기), C(View 조율)
**Input Ref**: Q4, Q5, Q6 (질문지 파일에 직접 답변)

---

## Gate Result
**Timestamp**: 2026-12-10T15:09:06Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G1 설계(재승인)
**Result**: pass
**Evidence**: ai/work/5/design.md 구조도·화면 흐름·구성 요소·테스트 대체 지점·D5 갱신(검색 화면 하나, SearchPresenter가 SearchResultPresenter 소유), 질문지 Q4~Q6 resolved, 사람 승인

---

## Gate Result
**Timestamp**: 2026-12-10T15:10:46Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G4 Red(검색 화면 하나)
**Result**: pass
**Evidence**: 새 테스트(포커스·입력별 목록 전환, 취소 시 마지막 검색어 복원, 화면 이동 없는 검색·재검색, 늦은 이전 응답 무시)가 SearchPresenter의 searchReposUseCase·isFocused·content·results·cancel과 SearchResultPresenter.search(_:) 미정의로 컴파일 실패

---

## Gate Result
**Timestamp**: 2026-12-10T15:13:33Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G4 Green(검색 화면 하나)
**Result**: pass
**Evidence**: verify.sh 빌드 경고 0, 70개 실행·통과(SearchFeatureTests 38). 시뮬레이터 수동 확인: 검색 결과가 화면 이동 없이 검색바 아래 표시, 결과에서 포커스 후 입력 시 자동완성 표시, 재검색 시 제자리 갱신, 취소 시 마지막 검색 결과로 복귀, 저장소 선택 뒤 뒤로 가면 결과 유지. 증거 ai/work/25/evidence/focus-autocomplete.png, research-in-place.png

---

## Decision Recorded
**Timestamp**: 2026-12-10T15:24:39Z
**Issue**: 25
**Event**: DECISION_RECORDED
**Decision**: Q7 A(크기 상한 초과 580줄을 받아들이고 PR 하나로 냄, 이유를 PR 본문에 적음)
**Options**: A/B/C
**Rejected**: B(선행 refactor 이슈 분리), C(PR 안에서 refactor·feat 커밋 분리)
**Input Ref**: Q7 (채팅 답변 "Q7 A안")

---

## Gate Result
**Timestamp**: 2026-12-10T15:27:51Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #27)
**Result**: pass
**Evidence**: 렌즈 4개(correctness, concurrency, test-quality, requirements) 지적 8건을 refuter로 반증. 생존 3건(신뢰도 50 이상): 늦은 이전 응답 실패 경로 테스트 없음(85), 재검색 중 로딩·result 초기화 미단언(82), design.md 6행 요약이 push 설계 그대로(70). 기각 5건: 스크롤로 키보드가 내려가면 입력과 결과 불일치(45, Q5 A안이 허용한 불일치의 변형), 첫 페이지 취소 시 로딩 고착(15, 취소 경로 없음), 재검색 뒤 결과 상태 미단언(20, 다른 테스트가 검증), design.md D4 모듈명·테스트 번들 목록(25·30, #24 잔재로 PR diff 밖). concurrency 렌즈 지적 없음

---

## Gate Result
**Timestamp**: 2026-12-10T15:34:59Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G4 Green(리뷰 지적 반영)
**Result**: pass
**Evidence**: 늦은 이전 실패 응답(첫 페이지·다음 페이지) 무시 테스트 2개, 재검색 대기 중 로딩·이전 결과 폐기 테스트 1개 추가. catch 안 generation 확인과 result = nil을 지운 변형에서 새 테스트 3개 실패 확인 후 원복. verify.sh 73개 실행·통과, 경고 0. design.md 6행 요약 갱신

---

## Gate Result
**Timestamp**: 2026-12-11T03:28:05Z
**Issue**: 25
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #27 CI verify 녹색(head 3f1977d, 테스트 73개), PR 5개 섹션·도식·스크린샷 2장, assignee·feature 라벨 일치, 셀프리뷰 생존 3건 모두 반영과 답글(기각 5건은 리뷰 본문), #25 완료 기준 4개 체크, README 10개 섹션 유지, 크기 상한 초과는 Q7 A안으로 승인, 사람 승인
**Timestamp**: 2026-12-11T03:54:05Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #29)
**Result**: pass
**Evidence**: 렌즈 4개(correctness, concurrency, test-quality, requirements)를 한 reviewer로 검토, 지적 3건. 생존 0건. 기각: 다음 페이지 연결 문제 테스트가 새 코드 없이도 통과(refuter 15, 이슈가 요구한 유지 테스트이고 connectivity를 idle로 바꾸는 회귀를 잡음), timeout이 총 시간이 아닌 유휴 시간 기준(refuter 20, Q1 맥락에 명시하고 사람이 선택), 스크린샷 없음(PR 본문에 unverified로 이미 공개, 반증 생략)

---

## Decision Recorded
**Timestamp**: 2026-12-11T03:40:21Z
**Issue**: 28
**Event**: DECISION_RECORDED
**Decision**: Q1 A 요청 timeout 15초(URLRequest.timeoutInterval), Q2 A RepoSearchError.connectivity와 SearchResultFailure.connection 추가, Q3 A 연결 문제 URLError 7개(notConnectedToInternet, networkConnectionLost, timedOut, cannotFindHost, cannotConnectToHost, dnsLookupFailed, dataNotAllowed)
**Options**: Q1 15·10·30초, Q2 case 하나·두 개·연관값, Q3 7개·2개·전부
**Rejected**: Q1 B·C, Q2 B·C, Q3 B·C
**Input Ref**: Q1, Q2, Q3 / HUMAN_INPUT "모두 A안"
**Timestamp**: 2026-12-11T04:00:02Z
**Issue**: 30
**Event**: DECISION_RECORDED
**Decision**: Q1 A 값 타입 RepoWebLoadState와 전환 메서드(위임 계층 불필요), Q2 A 실패한 URL 다시 불러오기(없으면 저장소 URL), Q3 A 링크 이동 실패도 같은 전체 오류 화면, Q4 A SearchFeature에 연결 문제 URLError 7개 집합을 따로 둠
**Options**: Q1 값 타입·Presenter·View 안 처리, Q2 실패 URL·저장소 URL·reload(), Q3 전체 오류·첫 실패만·배너, Q4 SearchFeature 중복·Domain 공용·공통 모듈
**Rejected**: Q1~Q4 B·C
**Input Ref**: Q1~Q4 / 질문지 파일 답변, HUMAN_INPUT "답변완료"

---

## Gate Result
**Timestamp**: 2026-12-11T03:46:09Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: G4 Red
**Result**: pass
**Evidence**: requestTimesOutAfter15Seconds(timeoutInterval 60), connectivityFailureBecomesConnectivity 7건(.network 반환), connectivityShowsConnectionFailure(.general 표시)가 의도한 이유로 실패. nextPageConnectivityShowsNextPageFailure는 기존 동작 고정용으로 통과
**Timestamp**: 2026-12-11T04:03:35Z
**Issue**: 30
**Event**: GATE_RESULT
**Gate**: G4 Red
**Result**: pass
**Evidence**: RepoWebLoadState 빈 구현에서 finishShowsPage, connectivityFailureShowsConnectionFailure(7건), otherFailureShowsGeneralFailure, webKitFailureShowsGeneralFailure, cancellationIsNotFailure, retryLoadsFailedURL 실패

---

## Gate Result
**Timestamp**: 2026-12-11T03:46:09Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: G4 Green
**Result**: pass
**Evidence**: verify.sh 77개 실행·통과(DataTests 14, DomainTests 19, GithubSearchTests 1, SearchFeatureTests 43), 경고 0

---

## Gate Result
**Timestamp**: 2026-12-11T03:46:50Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: tdd 자체 리뷰
**Result**: pass
**Evidence**: 렌즈 2개(correctness+concurrency, test-quality+requirements). 지적 2건은 문서 불일치(README 30·31·84·85행, design.md 129·133·155·157행)로 사실 확인만으로 판정 가능해 refuter 생략하고 반영. 코드·테스트 지적 없음(새 테스트 모두 변형 시 실패)
**Timestamp**: 2026-12-11T04:03:35Z
**Issue**: 30
**Event**: GATE_RESULT
**Gate**: G4 Green
**Result**: pass
**Evidence**: verify.sh 82개 실행·통과(SearchFeatureTests 50), 경고 0. 시뮬레이터에서 저장소 선택 시 오류 화면 없이 페이지 표시 확인. 오프라인 실패 화면은 unverified

---

## Decision Recorded
**Timestamp**: 2026-12-11T04:03:35Z
**Issue**: 30
**Event**: DECISION_RECORDED
**Decision**: tdd 자체 리뷰 지적 기각 3건, README·설계 문서 갱신 1건 반영
**Options**: 반영, 기각
**Rejected**: 재시도 후 취소로만 끝나면 로딩에 머묾(refuter 20, 실패 상태에서는 새 요청을 취소할 앞선 이동이 없음), 실패 URL 키가 없으면 이전 URL로 재시도(12, http(s) 실패에는 키가 항상 있음, 범위 밖), mailto·tel 링크가 오류 화면을 띄움(15, 보통 WebKit 102로 무시됨, 범위 밖)
**Input Ref**: tdd 자체 리뷰

---

## Gate Result
**Timestamp**: 2026-12-11T04:13:25Z
**Issue**: 30
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #31)
**Result**: pass
**Evidence**: 렌즈 4개(correctness, concurrency, test-quality, requirements)를 한 reviewer로 검토, 지적 2건. 생존 0건. 기각: README 기능 표가 수동 확인 전인데 완료(#30) 표기(refuter 20, 상태 열은 구현 완료 표기 관례이고 unverified는 PR 본문·이슈 체크박스가 맡음), fail의 NSURLErrorDomain 조건 제거를 잡는 테스트 없음(40, WebKit이 다른 도메인으로 음수 연결 코드를 내는 경로 없음). correctness·concurrency 지적 없음

---

## Gate Result
**Timestamp**: 2026-12-11T04:14:22Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #29 CI verify 녹색(head 3f8e5d3 기준 최신, 테스트 77개), PR 5개 섹션·도식, assignee·feature 라벨 일치, 셀프리뷰 생존 0건 코멘트, #28 완료 기준 3개 체크, README 10개 섹션 유지, 크기 상한 이하, 사람 승인. unverified: 오프라인 화면 스크린샷

---

## Gate Result 정정
**Timestamp**: 2026-12-11T04:14:31Z
**Issue**: 28
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: 직전 G6 항목의 head sha 정정: 3f8e5d3이 아니라 d3055fe. 머지 커밋 d2be356

---

## Gate Result
**Timestamp**: 2026-12-11T04:15:33Z
**Issue**: 30
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #31 CI verify 녹색(head 2578696, #29 위로 rebase 후, 로컬 verify 86개 통과), PR 5개 섹션·도식, assignee·feature 라벨 일치, 셀프리뷰 생존 0건 코멘트, #30 완료 기준 2개 체크, README 10개 섹션 유지(충돌 해결로 #28·#30 내용 합침), 크기 상한 이하, 사람 승인. unverified: 실패 시 오류 화면, 다시 시도로 다시 불러오기, 스크린샷

---

## Decision Recorded
**Timestamp**: 2026-12-11T04:22:28Z
**Issue**: 32
**Event**: DECISION_RECORDED
**Decision**: Q1 A SearchFeature 안에 ImageLoading·ImageCaching protocol과 구현(규모가 커지면 별도 target), Q2 A 디코딩 이미지 메모리 캐시만 직접 구현·원본 디스크 캐시는 URLCache, Q3 A 직접 구현 LRU(30MB·200개, 메모리 경고 시 비움), Q4 A ImageIO 다운샘플링
**Options**: Q1 SearchFeature·새 target·DesignSystem, Q2 메모리+URLCache·메모리+직접 디스크·메모리만, Q3 LRU·NSCache·상한 없음, Q4 ImageIO·preparingThumbnail·축소 없음
**Rejected**: Q1~Q4 B·C
**Input Ref**: Q1~Q4 / 질문지 파일 답변, HUMAN_INPUT "답변완료"

---

## Gate Result
**Timestamp**: 2026-12-11T04:25:34Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G1
**Result**: pass
**Evidence**: 이슈 #32, 열린 질문 0(Q1~Q4 resolved), design.md 구조도(검증 통과)·구성 요소 17~19·테스트 대체 지점 8~9·D8 결정별 3안과 사람 선택, 규모 점검(protocol마다 둔 이유 있음), 사람 승인 "G1·G2 승인"

---

## Gate Result
**Timestamp**: 2026-12-11T04:25:34Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G2
**Result**: pass
**Evidence**: plan.md 이슈 2개(#32 캐시 정책 약 160줄, 33 로더·썸네일 약 295줄), 이슈별 테스트 목록, 크기 상한 이하, 순서 #32 → 후속. #32 본문을 캐시 정책 범위로 줄이고 후속 이슈 발행, 사람 승인

---

## Gate Result
**Timestamp**: 2026-12-11T04:37:36Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G4 Red
**Result**: pass
**Evidence**: LRUImageCache 빈 구현에서 6개 실패(꺼내기, 개수·비용 상한, LRU, 큰 이미지, 같은 키 재삽입). costLimitEvictsUntilTotalFits는 기대값 계산 오류(4+4+6에서 key1만 버려도 10으로 상한 이하)라 여러 개를 버리는 의도대로 넣는 비용을 7로 고침

---

## Gate Result
**Timestamp**: 2026-12-11T04:37:36Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G4 Green
**Result**: pass
**Evidence**: verify.sh 95개 실행·통과(SearchFeatureTests 61), 경고 0. 빈 구현에서도 통과하던 3개는 removeAll 제거·키에서 maxPixelSize 제외 변형에서 실패 확인 후 원복

---

## Gate Result
**Timestamp**: 2026-12-11T04:39:07Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 지적 1건(상한 초과 재삽입 시 같은 키의 이전 이미지가 남아 protocol 문서 계약 위반), refuter 신뢰도 70으로 반영. Red 테스트 oversizedReinsertRemovesExistingImage 실패 확인 뒤 수정, verify.sh 96개 통과·경고 0

---

## Gate Result
**Timestamp**: 2026-12-11T04:53:31Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #34)
**Result**: pass
**Evidence**: review-lens 4건. 생존 1건: 비용 상한 퇴출의 LRU 순서 테스트 없음(55). 기각: README·design.md가 코드보다 앞섬(35, design.md는 #32·#33 계획 문서이고 README는 있는 타입만 적음), 재삽입 시 최신 갱신(10, markRecent가 같은 동작이라 변이가 동작을 바꾸지 않음), 음수 비용(25, 호출 경로 없음)

---

## Gate Result
**Timestamp**: 2026-12-11T04:55:35Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G4(리뷰 지적 반영)
**Result**: pass
**Evidence**: costLimitEvictsLeastRecentlyUsedFirst 추가. 구현은 이미 맞아 바로 통과하므로, 비용 퇴출을 LRU가 아닌 순서로 바꾼 변형에서 새 테스트만 실패함을 확인 후 원복. verify.sh 97개 통과·경고 0

---

## Gate Result
**Timestamp**: 2026-12-11T04:57:04Z
**Issue**: 32
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #34 head b27d03b CI verify 녹색, 5개 섹션·도식, assignee·feature 라벨, 완료 기준 4개 체크, 화면 변경 없음, README 갱신, 219줄·파일 3개(+테스트 1개), 셀프리뷰 코멘트와 사람 검토(1건 반영), 사람 승인 "CI 녹색이면 머지"

---


## Gate Result
**Timestamp**: 2026-12-11T04:50:01Z
**Issue**: 33
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red 5개 실패(undecodableDataThrows는 빈 구현과 같은 오류라 통과), Green verify.sh 103개 통과·경고 0. 뮤테이션(진행 중 요청 합치기 제거, 오류 종류 변경, 호출 취소 전파, 키에서 크기 제외)에서 각 테스트 실패 확인 후 원복

---

## Gate Result
**Timestamp**: 2026-12-11T04:50:01Z
**Issue**: 33
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 4건 중 refuter 통과 1건(같은 URL 다른 크기 로더 테스트 누락, 62) 반영. 기각: 디코딩의 actor 점유(10, self 미캡처 클로저라 nonisolated), 동시 요청 테스트 yield 대기(40), displayScale 변경(25, iPhone 전용). 시뮬레이터에서 빠른 스크롤 후 복귀 시 썸네일 유지 확인(ai/work/33/evidence/scroll-return.png)

---

## Gate Result
**Timestamp**: 2026-12-11T04:59:44Z
**Issue**: 33
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #35)
**Result**: pass
**Evidence**: review-lens(correctness, concurrency, test-quality, requirements) 지적 없음. 참고로 환경값 기본 로더(ImageLoader.fallback)는 주입을 빠뜨리면 별도 캐시로 동작하나 AppContainer가 주입해 실패 시나리오 없음

---

## Gate Result
**Timestamp**: 2026-12-11T05:01:08Z
**Issue**: 33
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #35 head 86dfa50 CI verify 녹색, 5개 섹션·도식·스크린샷, assignee·feature 라벨, 완료 기준 7/8 체크(즉시 표시·재검색 1개 unverified, PR 본문에 이유), README 갱신, 306줄·파일 6개, 셀프리뷰 지적 없음 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T05:07:21Z
**Issue**: 36
**Event**: DECISION_RECORDED
**Decision**: Q1 A 코드의 동적 UIColor로 라이트·다크 hex 쌍, Q2 A 라이트 보조 #767676·다크 본문 #F2F2F2·보조 #A0A0A0·표면 #1C1C1E·주색 #9B51E0·강조 유지, Q3 A SearchFeatureTests에 대비 테스트
**Options**: Q1 동적 UIColor·Asset Catalog·시스템 색, Q2 라이트 보조 변경+다크·다크만·작은 글자 본문색, Q3 SearchFeatureTests·DesignSystemTests 신설·테스트 없음
**Rejected**: Q1~Q3 B·C
**Input Ref**: Q1~Q3 / 질문지 파일 답변, HUMAN_INPUT "답변완료"

---

## Gate Result
**Timestamp**: 2026-12-11T05:13:12Z
**Issue**: 36
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red: DesignTokenContrastTests에서 라이트 보조색·다크 본문/주색 대비, 다크 표면 실패. Green: verify.sh 107개 통과·경고 0. 시뮬레이터 라이트·다크 스크린샷(ai/work/36/evidence/*-after.png)

---

## Gate Result
**Timestamp**: 2026-12-11T05:14:18Z
**Issue**: 36
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 5건, 반영 0건. 기각: 강조색 라이트 대비 3.07:1(40, 범위 밖·Q2 강조 유지 결정. 사실이므로 사람에게 처리 방법을 물음), 보조색 on 표면(15, 표면 위 보조색은 아이콘뿐), getRed 반환값 무시(8, 실패 경로 없음), systemBackground·동적 provider(실패 시나리오 없음)

---

## Decision Recorded
**Timestamp**: 2026-12-11T05:17:40Z
**Issue**: 36
**Event**: DECISION_RECORDED
**Decision**: Q2 보완: 라이트 강조색 #FA622F → #C4421A(흰 배경 5.07:1), 다크 #FA622F 유지, 대비 테스트에 강조색 추가
**Options**: #36에서 같이 수정, 알려진 한계로 두고 커밋
**Rejected**: 알려진 한계로 두기
**Input Ref**: Q2 / HUMAN_INPUT "#36에서 같이 수정"

---

## Gate Result
**Timestamp**: 2026-12-11T05:23:29Z
**Issue**: 36
**Event**: GATE_RESULT
**Gate**: G4(강조색 보완)
**Result**: pass
**Evidence**: 대비 테스트에 강조색 추가, 이전 값 #FA622F에서 라이트 케이스 실패 확인, #C4421A로 verify.sh 107개 통과·경고 0, light-recent-after.png

---

## Gate Result
**Timestamp**: 2026-12-11T05:28:29Z
**Issue**: 36
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #40)
**Result**: pass
**Evidence**: review-lens(correctness, test-quality, requirements) 지적 없음. 스크린샷 링크 6개 유효, README·design.md 색 값과 코드 일치, audit 마스킹 누락 없음

---

## Gate Result
**Timestamp**: 2026-12-11T05:28:57Z
**Issue**: 36
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #40 head ae344b8 CI verify 녹색, 5개 섹션·도식 생략 이유·전후 스크린샷, assignee·bug 라벨, 완료 기준 2/4 체크(수동 2개 미체크, PR 본문에 이유), README 갱신, 66줄·파일 3개, 셀프리뷰 지적 없음 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T05:31:20Z
**Issue**: 37
**Event**: DECISION_RECORDED
**Decision**: Q1 A 직접 만든 StateMessageView(전체 화면·행 두 크기), Q2 A 상태 7개 아이콘·제목·안내 표, Q3 A 다시 시도 borderedProminent+주색 통일, Q4 A retry는 실패 상태에서만 진행하고 즉시 로딩 전환
**Options**: Q1 A/B ContentUnavailableView+행 직접/C 전부 ContentUnavailableView, Q2 A/B 검색어 지우기 버튼/C 아이콘 없음, Q3 A/B bordered/C 혼용 유지, Q4 A/B View 플래그/C 디바운스
**Rejected**: 각 질문 B·C안
**Input Ref**: Q1~Q4 / HUMAN_INPUT "완료"(questions.md 직접 답변)

---

## Gate Result
**Timestamp**: 2026-12-11T05:35:28Z
**Issue**: 37
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red 1: 다시 시도 중복 차단 테스트 4개 실패(빌드 캐시가 패키지를 다시 컴파일하지 않아 이 워크트리 DerivedData 삭제 후 재실행). Red 2: StateMessage 매핑 테스트 4개가 빈 stub에서 실패. Green: verify.sh 115개 통과·경고 0. 빈 상태 라이트·다크 스크린샷

---

## Gate Result
**Timestamp**: 2026-12-11T05:35:51Z
**Issue**: 37
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens(correctness, test-quality, requirements) 지적 없음. 중복 차단은 MainActor에서 guard 직후 동기 전환, async let 테스트는 guard 제거 시 실패, 다시 시도 버튼은 별도 접근성 요소

---

## Gate Result
**Timestamp**: 2026-12-11T05:43:28Z
**Issue**: 37
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #41)
**Result**: pass
**Evidence**: review-lens(correctness, test-quality, requirements) 지적 없음. 07a0fa4 RepoWebView가 URL? 반환에 맞음(코드 대조), 스크린샷 링크·도식 타입 이름·README·design.md 일치, audit 마스킹 누락 없음

---

## Gate Result
**Timestamp**: 2026-12-11T05:44:21Z
**Issue**: 37
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #41 head 1ae3677 CI verify 녹색, 5개 섹션·도식·빈 상태 스크린샷, assignee·feature 라벨, 완료 기준 2/4 체크(오류 화면·스크린샷 unverified, PR 본문에 이유), README·design.md 갱신, 194+62줄·파일 10개, 셀프리뷰 지적 없음 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T05:46:13Z
**Issue**: 38
**Event**: DECISION_RECORDED
**Decision**: Q1 A 버튼 label에 최소 44pt frame·contentShape, DesignTokens.Size.minTouchTarget. Q2 A 최근 검색어 행을 VoiceOver 요소 하나(기본 동작 선택, 사용자 지정 동작 삭제). Q3 A StateMessageView 표시 시 Announcement로 제목·안내 읽음. Q4 A 단위 테스트는 알림 문장과 44pt 값, 나머지 수동
**Options**: Q1 A/B 여백 확대/C swipeActions, Q2 A/B 두 요소/C A+swipeActions, Q3 A/B 초점 이동/C Presenter 알림 protocol, Q4 A/B ViewInspector/C XCUITest
**Rejected**: 각 질문 B·C안
**Input Ref**: Q1~Q4 / HUMAN_INPUT "모두 추천안"

---

## Gate Result
**Timestamp**: 2026-12-11T05:53:20Z
**Issue**: 38
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Red: announcement 2개·minTouchTarget 1개가 stub에서 실패. Green: verify.sh 118개 통과·경고 0. 시뮬레이터 기본·가장 큰 Dynamic Type 스크린샷(ai/work/38/evidence/)

---

## Gate Result
**Timestamp**: 2026-12-11T05:54:35Z
**Issue**: 38
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 5건, 반영 0건. 기각: 검색바 여백 제거(15, 가장 큰 글자 스크린샷에서 닿지 않음), 상수 크기 테스트(15, Q4 A 승인 범위), Voice Control 삭제 라벨(30, Q2 A 의도된 결과, PR 수동 확인 항목에 추가), 목록 행 재알림(35, 드물고 해 없음). 알림 발송 자체 미테스트는 수동 항목으로 unverified

---

## Gate Result
**Timestamp**: 2026-12-11T05:58:06Z
**Issue**: 38
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #42)
**Result**: pass
**Evidence**: review-lens 지적 없음, 경미 1건(README 커밋이 기능 커밋 뒤) 기각: pr 단계에서 README를 갱신하는 흐름이고 #36·#37과 같은 순서, squash 머지라 영향 없음. 스크린샷 링크·체크박스·README·design.md·audit 마스킹 확인

---

## Gate Result
**Timestamp**: 2026-12-11T05:59:03Z
**Issue**: 38
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #42 head f949c4f CI verify 녹색, 5개 섹션·도식 생략 이유·기본/가장 큰 글자 스크린샷, assignee·bug 라벨, 완료 기준 2/5 체크(VoiceOver·알림·Dynamic Type 판정은 unverified, PR 본문에 이유), README·design.md 갱신, 58+9줄·파일 8개, 셀프리뷰 지적 없음 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:00:33Z
**Issue**: 39
**Event**: DECISION_RECORDED
**Decision**: Q1 A DesignTokens.Font 역할 상수(값은 현재 Dynamic Type 스타일). Q2 A 섹션 헤더 세 곳 footnote.semibold+보조색. Q3 A .padding(.horizontal)을 Spacing.medium으로. Q4 A 새 단위 테스트 없이 verify.sh와 grep 0건, 값 유지 교체와 헤더 통일 커밋 분리
**Options**: Q1 A/B 고정 크기/C ViewModifier, Q2 A/B 본문색/C 역할 분리, Q3 A/B 의미 토큰/C 기본값 유지, Q4 A/B 토큰 값 테스트/C verify.sh grep
**Rejected**: 각 질문 B·C안
**Input Ref**: Q1~Q4 / HUMAN_INPUT "모두 추천안"

---

## Gate Result
**Timestamp**: 2026-12-11T06:01:38Z
**Issue**: 39
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: Q4 A로 새 테스트 없음. 값 유지 교체 후 verify.sh 118개 통과, 헤더 통일 후 다시 통과·경고 0. SearchFeature 직접 지정 글꼴·토큰 없는 padding grep 0건. 라이트·다크 스크린샷

---

## Gate Result
**Timestamp**: 2026-12-11T06:02:19Z
**Issue**: 39
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 1건, 반영 0건. 기각: 스켈레톤 헤더 보조색 누락(12, List 전체에 redacted placeholder가 적용되어 글자 색이 화면·VoiceOver에 드러나지 않음). 값 동일 교체·grep 0건·미사용 토큰 없음 확인

---

## Gate Result
**Timestamp**: 2026-12-11T06:04:11Z
**Issue**: 39
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #43)
**Result**: pass
**Evidence**: review-lens 지적 없음. f988aae 값 동일 교체 10곳, eec994d 헤더 3곳만 변경, PR grep 0건 재실행, 스크린샷 링크·README·design.md·체크박스 일치, audit 마스킹 누락 없음

---

## Gate Result
**Timestamp**: 2026-12-11T06:04:53Z
**Issue**: 39
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #43 head de0cd43 CI verify 녹색, 5개 섹션·도식 생략 이유·라이트/다크 스크린샷, assignee·refactor 라벨, 완료 기준 3/4 체크(스크린샷 판정 unverified), README·design.md 갱신, 28+14줄·파일 7개, 셀프리뷰 지적 없음 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:19:13Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: 실기기 iPhone 15·Release로 전 항목 측정
**Options**: A 실기기 Release, B 시뮬레이터+실기기 혼합, C 시뮬레이터만
**Rejected**: B, C
**Input Ref**: Q1 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:19:13Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: UI 테스트 타깃으로 시나리오 자동화, measure(metrics:)와 xctrace 병행
**Options**: A UI 테스트 자동화, B 수동 조작, C 앱 내 데모 모드
**Rejected**: B, C
**Input Ref**: Q2 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:19:13Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: CPU·메모리·스크롤은 고정 응답, 네트워크만 실제 API
**Options**: A 실제 API, B 고정 응답, C 혼합
**Rejected**: A, B
**Input Ref**: Q3 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:19:13Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: 절대 기준(누수 0, hitch 5 ms/s 미만, 세대별 증가 0, 중복 요청 0)과 10% 회귀 기준
**Options**: A 절대+상대, B 상대 개선률, C 기준 없음
**Rejected**: B, C
**Input Ref**: Q4 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:19:13Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: 요약·캡처·export만 커밋, trace 미커밋
**Options**: A 요약만 커밋, B Release 첨부, C trace 커밋
**Rejected**: B, C
**Input Ref**: Q5 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T06:21:30Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: 측정 전용 scheme GithubSearchPerf(Release, UI 테스트만), 고정 응답은 앱 타깃에 두고 -useFixtureNetwork일 때만 켬
**Options**: A 별도 scheme+launch argument, B 기존 scheme에 UI 테스트, C Profile 빌드 구성
**Rejected**: B, C
**Input Ref**: Q6 / HUMAN_INPUT "Q6 A·G1 승인"

---

## Gate Result
**Timestamp**: 2026-12-11T06:21:30Z
**Issue**: 44
**Event**: GATE_RESULT
**Gate**: G1
**Result**: pass
**Evidence**: 이슈 #44, 수용 기준 6개 판정 가능, 열린 질문 0(Q1~Q6), design.md 구조도·측정 흐름·구성 요소 표·테스트 대체 지점(URLProtocol)·결정 기록, 수용 기준별 담당, 규모 점검(앱 코드 1개, 패키지 변경 없음), 사람 승인 "Q6 A·G1 승인"

---

## Gate Result
**Timestamp**: 2026-12-11T06:22:50Z
**Issue**: 44
**Event**: GATE_RESULT
**Gate**: G2
**Result**: pass
**Evidence**: G1 통과, plan.md 이슈 5단계(하위 #45 test, #46 harness, #47 docs, 개선 이슈는 기준선 뒤 G2 재승인, #48 docs), 수용 기준 연결, 이슈별 테스트 목록, 크기 상한 이하, 순서 1→2→3→4→5, 사람 승인 "G2 승인·발행"

---

## Gate Result
**Timestamp**: 2026-12-11T06:48:34Z
**Issue**: 45
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: FixtureURLProtocolTests 먼저 실패(스텁 URLError·false) 확인 뒤 구현, verify.sh 123개 실행·통과·경고 0. GithubSearchPerf로 시뮬레이터에서 S1~S5 UI 테스트 통과(S3는 입력 끊김 수정 뒤 재실행). 실기기 측정은 unverified

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:00:59Z
**Issue**: 44
**Event**: DECISION_RECORDED
**Decision**: 성능 점검 작업 종료. 과제 규모·요구사항 대비 과도하다고 판단해 관련 변경을 머지하지 않고 제거, #44~#48 not planned로 닫음. 기존 기능·테스트 유지(verify.sh 118개 통과)
**Options**: 1 간소화(1회 측정), 2 전부 중단, 3 다른 방식
**Rejected**: 1, 3
**Input Ref**: HUMAN_INPUT "성능 테스트 관련 변경 사항 제거 / 판단을 이슈에 기록 후 종료 / 기존 기능 및 테스트는 유지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:13:34Z
**Issue**: 49
**Event**: DECISION_RECORDED
**Decision**: audit 원본은 실행할 때 raw.githubusercontent.com main에서 fetch, ?src=로 위치 지정
**Options**: A raw fetch, B 배포 때 복사, C Contents API
**Rejected**: B, C
**Input Ref**: Q1 / HUMAN_INPUT "답변완료"(questions.md 직접 답변)

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:13:34Z
**Issue**: 49
**Event**: DECISION_RECORDED
**Decision**: Pages는 main /docs 폴더 브랜치 배포
**Options**: A /docs 브랜치 배포, B Actions 배포, C gh-pages 브랜치
**Rejected**: B, C
**Input Ref**: Q2 / HUMAN_INPUT "답변완료"(questions.md 직접 답변)

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:13:34Z
**Issue**: 49
**Event**: DECISION_RECORDED
**Decision**: 파서를 ES module로 분리해 node --test로 테스트, CI 단계 추가
**Options**: A node --test+CI, B 로컬만, C 수동 확인
**Rejected**: B, C
**Input Ref**: Q3 / HUMAN_INPUT "답변완료"(questions.md 직접 답변)

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:13:34Z
**Issue**: 49
**Event**: DECISION_RECORDED
**Decision**: 여러 줄 값은 textContent와 pre-wrap으로 원문 표시
**Options**: A 텍스트, B 일부 Markdown 변환, C CDN 라이브러리
**Rejected**: B, C
**Input Ref**: Q4 / HUMAN_INPUT "답변완료"(questions.md 직접 답변)

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:19:09Z
**Issue**: 50
**Event**: DECISION_RECORDED
**Decision**: Export 내용은 사람 입력(시스템 블록 제외)·AI 답변·도구 호출 한 줄 요약, 도구 출력·내부 추론 제외
**Options**: A 대화+도구 요약, B +도구 출력 20줄, C 원본 JSONL
**Rejected**: B, C
**Input Ref**: Q1 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:19:09Z
**Issue**: 50
**Event**: DECISION_RECORDED
**Decision**: ai/transcripts/에 Markdown 분할(파일당 500KB 이하)과 목차, README 링크
**Options**: A ai/transcripts Markdown, B docs HTML, C Release 첨부
**Rejected**: B, C
**Input Ref**: Q2 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:19:09Z
**Issue**: 50
**Event**: DECISION_RECORDED
**Decision**: mask.py 규칙 + 치환표(이름·이메일·회사·팀 ID·UDID·기기), 커밋 전 재검색 0건과 사람 검토
**Options**: A 규칙+검사+검토, B 무관 문단 삭제 추가, C 수동
**Rejected**: B, C
**Input Ref**: Q3 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:19:09Z
**Issue**: 50
**Event**: DECISION_RECORDED
**Decision**: #50을 먼저 머지하고 #49 재개
**Options**: A #50 먼저, B #49 먼저, C 병렬 세션
**Rejected**: B, C
**Input Ref**: Q4 / HUMAN_INPUT "모두 추천안"

---

## Gate Result
**Timestamp**: 2026-12-11T07:21:14Z
**Issue**: 50
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: export_transcript 단위 테스트 9개(Red 7개 실패 확인 뒤 구현, UUID 경계 테스트 추가) 통과. 가림 재검색: 이메일·토큰·Bearer·/Users·UDID·전화·치환표 원문 0건. verify.sh 118개 통과(앱 코드 변경 없음). 사람 검토 unverified

---

## Gate Result
**Timestamp**: 2026-12-11T07:22:58Z
**Issue**: 50
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens privacy·correctness·test-quality. 개인정보 잔존 0건(가림표 키 16개·이메일·UDID·토큰·경로·팀 ID 대조). 지적 8건 반영 0건. 기각: GitHub 아이디(공개 저장소 소유자), 작업 체계 용어(개인정보 아님), pasted_content 태그(가독성만), timestamp 없음(10, 실제 0건), local-command 접두사(30, 실제 0건), HOME 의존 테스트(15, 로컬 전용), 테스트 보강(25), 재검사 스크립트(35, 검사 결과는 G4 기록에 남김)

---

## Gate Result
**Timestamp**: 2026-12-11T07:25:23Z
**Issue**: 50
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #51)
**Result**: pass
**Evidence**: review-lens 개인정보·요구사항 지적 없음(실제 값 0건, 가림표 미포함, 템플릿 5개 섹션, 완료 기준 4/4, audit 커밋 마지막). 경미 2건 기각: open() 인코딩 미지정(로컬 UTF-8 전용 실행, 산출물 영향 없음), 자른 뒤 가림(경계 부분 일치 검사 0건)

---

## Gate Result
**Timestamp**: 2026-12-11T07:25:53Z
**Issue**: 50
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #51 head eb9cc6b CI verify 녹색, 5개 섹션·Mermaid 도식, assignee·docs 라벨, 완료 기준 4/4(사람 검토 포함), README 링크, 셀프리뷰 코멘트와 사람 검토, 사람 승인 "머지"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:28:17Z
**Issue**: 49
**Event**: DECISION_RECORDED
**Decision**: 크기 상한(400줄)을 넘는 538줄을 #49 한 PR로 올림(예외)
**Options**: A 이슈 분할 / B 한 PR 예외 / C CSS 축소
**Rejected**: A(추천안, PR 2개), C(화면 품질 저하)
**Input Ref**: Q5 / HUMAN_INPUT "#49 한 PR로 예외"

---

## Gate Result
**Timestamp**: 2026-12-11T07:28:17Z
**Issue**: 49
**Event**: GATE_RESULT
**Gate**: G4
**Result**: pass
**Evidence**: node --test 파서 테스트 6개(Red 6개 실패 확인 뒤 구현) 통과. 실제 ai/audit.md 156건 파싱 오류 없음. 로컬 서버에서 Viewer 확인: 156건 표시, 검색·이슈·결과·종류 필터, 모두 펼치기·접기, 순서 전환, 모바일·다크 모드, 콘솔 오류 0. 앱 코드 변경 없음

---

## Gate Result
**Timestamp**: 2026-12-11T07:30:38Z
**Issue**: 49
**Event**: GATE_RESULT
**Gate**: 자체 리뷰
**Result**: pass
**Evidence**: review-lens 지적 10건, refuter 기준 50 이상 4건 반영: ?src= 스킴 검증 resolveSource(55, Red 확인 뒤 구현, 테스트 7개 통과, 브라우저에서 javascript: 차단 확인), 검색 중 펼침 유지(60), 펼침 표시·focus-visible(50), CLAUDE.md 구조에 docs/(55). 기각: 시간 정렬(25, 역전 2건·날짜 경계 0), 값 안 경계 오탐(35, 실제 0건), CDN 5분 지연(10, Q1 수용), setup-node(15, 러너 인터넷 됨), Pages 미설정(40, PR에 unverified), 테스트 보강(30), status role(35)

---

## Gate Result
**Timestamp**: 2026-12-11T07:34:00Z
**Issue**: 49
**Event**: GATE_RESULT
**Gate**: 머지 전 셀프리뷰(PR #52)
**Result**: pass
**Evidence**: review-lens 지적 3건. 반영: 종류를 모두 끄면 전체가 보이던 필터(85, Red 확인 뒤 수정, 테스트 8개 통과, 브라우저에서 0건 확인). 스크린샷 누락(30)은 기준 미달이나 G6 UI 스크린샷 조건이라 ai/work/49/evidence/에 라이트·다크·모바일 캡처 추가. 기각: 5종 밖 Event 값이 숨겨짐(25, 실제 0건, Event 없는 옛 항목은 OTHER로 표시)

---

## Gate Result
**Timestamp**: 2026-12-11T07:35:26Z
**Issue**: 49
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #52 head 52a0d23 CI verify 녹색(setup-node·파서 테스트·verify.sh 모두 성공), 5개 섹션·Mermaid 도식·스크린샷, assignee·harness 라벨, 완료 기준 3/5(남은 2개는 머지 뒤 Pages 확인), 크기 상한 예외 Q5, 셀프리뷰 코멘트와 사람 검토, 사람 승인 "CI 녹색이면 머지"

---

## Gate Result
**Timestamp**: 2026-12-11T07:36:20Z
**Issue**: 49
**Event**: GATE_RESULT
**Gate**: 머지 뒤 Pages 확인
**Result**: unverified
**Evidence**: Pages는 이미 main /docs로 설정돼 있었고 이전 빌드는 docs/ 부재로 errored. 머지 뒤 빌드 재요청 → built, https://moon-hj.github.io/GithubSearch/ 200, raw main audit 160건 표시(PR #52 항목 포함). 완료 기준 "Pages 주소에서 열림" pass. "재배포 없이 새 항목 반영"은 이번 머지가 Pages 빌드와 같은 커밋이라 증명이 되지 않아 다음 audit 머지 때 확인(unverified)

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:43:42Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: README 구성 변경 전에 harness 이슈로 doc-writer 섹션 표·G6 조건을 먼저 바꿈
**Options**: A harness 이슈 먼저 / B #53에서 함께 / C 10개 섹션 유지
**Rejected**: B(한 PR 의도 둘), C(방문자 관점 요구 미충족)
**Input Ref**: Q1 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:43:42Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: 실제 API로 캡처·녹화, 상태 화면은 재현 가능한 것만, 앱 코드 변경 없음
**Options**: A 실제 API / B DEBUG fixture 장치 / C 기존 스크린샷 재사용
**Rejected**: B(과제 범위 대비 과함), C(디자인 변경 전 화면 섞임)
**Input Ref**: Q2 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:43:42Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: simctl 녹화 → AVFoundation 프레임 → Pillow GIF
**Options**: A Swift+Pillow / B ffmpeg 설치 / C MOV 링크만
**Rejected**: B(도구 설치 필요), C(README에서 바로 안 보임)
**Input Ref**: Q3 / HUMAN_INPUT "모두 추천안"

---

## Decision Recorded
**Timestamp**: 2026-12-11T07:43:42Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: User Flow Diagram은 HTML·SVG 배치 후 headless Chrome PNG
**Options**: A HTML→PNG / B Pillow 직접 그림 / C 디자인 도구 수작업
**Rejected**: B(수정 번거로움), C(재현 불가)
**Input Ref**: Q4 / HUMAN_INPUT "모두 추천안"

---


## G6 PR 판정 (#55)
**Timestamp**: 2026-12-11T07:59:22Z
**Issue**: 54
**Event**: GATE_RESULT
**Gate**: G6
**Result**: pass
**Evidence**: PR #55 CI verify pass(62a267a), 셀프리뷰 생존 2건 반영(4e2a54c, 459f74c)·1건 기각, 이슈 완료 기준 3개 체크, harness 라벨·assignee 일치, 사람 머지 승인

## Q5 결정 기록
**Timestamp**: 2026-12-11T08:12:38Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: DEVELOPMENT.md 4번은 작업 흐름 중심(단계·사람 개입·검증 장치)
**Options**: A 흐름 중심 / B 흐름+회고 / C 링크 목록
**Rejected**: B(회고 문장 필요·분량), C(흐름 파악에 여러 문서 필요)
**Input Ref**: Q5 / HUMAN_INPUT "모두 추천안"

---


## Q6 결정 기록
**Timestamp**: 2026-12-11T08:12:38Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: DEVELOPMENT.md 5번은 후보 5개 모두 선택·대가·바꿀 조건 한 줄씩
**Options**: A 5개 모두 / B 사용자 노출 한계만 / C A+사람 추가 항목
**Rejected**: B(검증 범위 빈틈 누락), C(추가 문장 필요)
**Input Ref**: Q6 / HUMAN_INPUT "모두 추천안"

---


## Q7 결정 기록
**Timestamp**: 2026-12-11T08:15:02Z
**Issue**: 53
**Event**: DECISION_RECORDED
**Decision**: README 스크린샷은 저장소 상대 경로 유지, doc-writer 문구는 별도 harness 이슈로 수정
**Options**: A 상대 경로+규칙 수정 이슈 / B 커밋 sha 링크 / C 상대 경로+PR 본문 예외만
**Rejected**: B(커밋 순서 규칙 충돌, 옛 이미지 고정), C(같은 지적 반복)
**Input Ref**: Q7 / HUMAN_INPUT "A안(추천)"

---

