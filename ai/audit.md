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

