---
name: tdd
description: 이슈 하나를 이슈 브랜치에서 developer로 Red → Green(G4) 구현하고, reviewer·refuter로 자체 리뷰한 뒤 기능별로 커밋하고 pr로 넘긴다. "구현해줘", "/tdd <이슈>"에 사용.
---
# tdd

1. 이슈 번호를 확인하고 `ai/current-work`에 쓴다. 없으면 멈추고 이슈 발행을 제안한다. `main` 최신에서 `<접두사>/<이슈번호>-<slug>` 브랜치를 만든다(접두사는 라벨 표: feature→`feat/`, bug→`fix/`, refactor→`refactor/`, test→`test/`, docs→`docs/`, chore·harness→`chore/`).
2. 작업 단위마다 `developer`가 테스트를 먼저 쓰고(Red, 의도한 이유로 실패하는지 확인), 최소 구현과 정리를 한다. 버그는 재현 테스트부터.
3. `verifier`로 `scripts/verify.sh`를 돌려 G4(빌드 성공·경고 0, 기대 번들마다 1개 이상 실행, 전체 통과)를 audit `GATE_RESULT`로 남긴다. 같은 원인 3회 실패면 사람을 부른다.
4. 기다리는 방법: `verify.sh`는 백그라운드로 돌리고 완료 알림을 기다린다. `pgrep -f verify.sh` 폴링은 자기 자신을 찾아 끝나지 않으므로 쓰지 않는다. 같은 검증을 겹쳐 돌리지 않는다.
5. 러너 멈춤(`hung before establishing connection`, `failed to bless service hub`, 종료 124): `verifier`가 `status: blocked`를 돌려주면 사람 확인 뒤 `xcrun simctl shutdown all`과 CoreSimulator 서비스 재시작(`killall -9 com.apple.CoreSimulator.CoreSimulatorService`, 다른 세션 시뮬레이터도 꺼짐)을 하고 1회만 다시 돌린다. 또 멈추면 `unverified`로 두고 CI로 판정한다.
6. 커밋: ① md 문서 ② 기능별 커밋(구현과 테스트를 함께, 커밋마다 빌드 유지). 제목 `<type>: <요약> (#<id>)`, 본문은 왜 바꿨는지 1~3줄. `ai/audit.md`는 커밋하지 않는다.
7. 자체 리뷰: 렌즈별(correctness, concurrency, test-quality, requirements) `reviewer`를 병렬로 돌리고, 지적이 있을 때만 지적마다 `refuter`로 반증한다. 살아남은 지적은 `fix:` 커밋(본문 첫 줄 `리뷰 지적: <요약>`)으로 반영하고, 기각은 `DECISION_RECORDED`로 남긴다.
8. 범위 밖 하네스 변경(`scripts/`, CI, `.claude/`)이 필요해지면 그 자리에서 묻는다. 기본안은 별도 `harness` 이슈를 먼저 머지하고 이 브랜치를 그 위로 rebase하는 것이다. 작업 PR에 넣기로 하면 그 결정을 질문지와 `plan.md`에 적는다. 범위 안 새 작업이나 크기 상한을 넘는 일은 사람 확인 뒤 새 이슈로 발행한다.
9. subagent가 `status: blocked|failed`를 돌려주면 사람에게 묻고 멈춘다. 끝나면 묻지 않고 `pr`로 넘어간다.

금지: Red 테스트를 Green에서 약하게 고치지 않음. 리팩터링과 동작 변경을 한 커밋에 섞지 않음. `main`에 커밋하지 않음. push하지 않음.
