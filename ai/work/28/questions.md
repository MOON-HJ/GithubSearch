# 질문지: 28

상태: resolved

## Q1. 요청 timeout을 몇 초로 하나요?
- 맥락: 지금은 `URLSession.shared` 기본값(`timeoutIntervalForRequest` 60초)이라 응답이 없으면 최대 60초 동안 로딩만 보임. 이 값은 다음 데이터가 오기까지 기다리는 시간이라, 느리지만 받고 있는 응답은 끊지 않음
- 기다리는 작업: `GitHubRepoSearchRepository` 요청 설정과 테스트
- 선택지:
  - [x] A안: 15초 **(추천)**
    - 이점: 느린 모바일 망에서도 정상 응답을 거의 끊지 않으면서 60초보다 4배 빨리 오류를 알림 / 한계점: 끊긴 연결을 알아차리기까지 여전히 15초 / 영향도 하
  - [ ] B안: 10초
    - 이점: 오류를 더 빨리 보여 줌 / 한계점: 느린 망에서 검색 API(첫 응답이 느릴 때가 있음)를 오류로 끊을 수 있음 / 영향도 하
  - [ ] C안: 30초
    - 이점: 정상 응답을 끊을 일이 거의 없음 / 한계점: 기다리는 시간 단축 효과가 작음 / 영향도 하
  - [ ] 기타:
- 추천 이유: 단축 효과와 오탐 위험 사이의 중간값. 요청 단위(`URLRequest.timeoutInterval`)로 두어 `URLSession.shared`를 그대로 씀
- 답변: A
- 반영 결과:

## Q2. 연결 문제를 오류 타입에서 어떻게 나누나요?
- 맥락: `RepoSearchError`(Domain)는 `rateLimited`, `cancelled`, `network`, `decoding` 네 가지. 오프라인·timeout도 지금은 `network`라 화면에 "검색 결과를 불러오지 못했습니다" 하나만 보임. Domain enum에 case를 더하면 UseCase·Presenter의 `switch`가 함께 바뀜(계층·protocol·의존 방향은 그대로)
- 기다리는 작업: Data 변환, Presenter 상태, 화면 문구, 테스트 목록
- 선택지:
  - [x] A안: case 하나 `connectivity`(오프라인·timeout 등 연결 문제)를 더하고, 화면도 실패 이유 하나(`connection`)를 더함 **(추천)**
    - 이점: 사용자가 할 일(연결 확인 뒤 다시 시도)이 같은 원인을 한 문구로 묶음. 변경이 작음 / 한계점: timeout과 오프라인을 화면에서 구분하지 못함 / 영향도 중: Domain enum, Data, SearchFeature 상태·문구
  - [ ] B안: `offline`과 `timedOut` 두 case로 나누고 문구도 두 가지
    - 이점: 원인을 정확히 알림 / 한계점: 사용자 행동은 같은데 분기·테스트가 두 배 / 영향도 중
  - [ ] C안: Domain은 그대로 두고 `network`에 연관값(`URLError.Code` 등)을 붙여 Presenter가 고름
    - 이점: case 수 유지 / 한계점: Foundation 오류 코드가 Domain 계약으로 새고 `Equatable` 비교가 복잡해짐 / 영향도 중
  - [ ] 기타:
- 추천 이유: 화면에서 사용자에게 필요한 구분은 "내 연결 문제인가"뿐이고, Domain에 Foundation 타입을 들이지 않음
- 답변: A
- 반영 결과:

## Q3. 어떤 `URLError`를 연결 문제로 보나요?
- 맥락: Q2에서 연결 문제를 나누면 `URLError` 코드 중 무엇을 넣을지 정해야 함. 나머지는 지금처럼 `network`(일반 오류)
- 기다리는 작업: Data 변환 테스트 목록
- 선택지:
  - [x] A안: `notConnectedToInternet`, `networkConnectionLost`, `timedOut`, `cannotFindHost`, `cannotConnectToHost`, `dnsLookupFailed`, `dataNotAllowed`(셀룰러 데이터 꺼짐) **(추천)**
    - 이점: 단말 쪽 연결 문제를 대부분 덮음 / 한계점: 서버 장애로 접속이 안 될 때(`cannotConnectToHost`)도 "연결 확인" 문구가 나옴 / 영향도 하
  - [ ] B안: `notConnectedToInternet`, `timedOut`만
    - 이점: 이슈 범위에 딱 맞고 오탐이 없음 / 한계점: 연결 끊김·DNS 실패는 일반 오류로 남음 / 영향도 하
  - [ ] C안: `URLError` 전부(취소 제외)
    - 이점: 단순 / 한계점: 인증서 오류 등 연결과 무관한 것도 연결 문제로 안내 / 영향도 하
  - [ ] 기타:
- 추천 이유: 사용자가 연결을 확인하면 풀릴 가능성이 높은 코드만 묶음
- 답변: A
- 반영 결과:
