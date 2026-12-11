---
name: pr
description: 구현이 끝난 이슈 브랜치에 스크린샷·README·DEVELOPMENT.md·도식을 갱신하고, 이슈 완료 기준을 체크하고, 작업 이유를 물어 PR 본문을 쓴 뒤 사람 확인을 받아 rebase·audit 커밋·push·PR 생성·CI 확인을 하고, 머지 전 셀프리뷰 지적을 PR 코멘트로 남겨 사람 검토와 반영을 거친 뒤 squash 머지(G6)한다. "PR 올려줘", "/pr"에 사용.
---
# pr

1. 이슈 번호를 확인하고 `ai/current-work`에 쓴다. 질문지에 열린 질문이 있으면 알리고 멈춘다.
2. UI가 바뀌었으면 `verifier`가 `scripts/capture.sh <id> <화면이름>`으로 스크린샷을 찍는다(`ai/work/<id>/evidence/`). 스크린샷은 브랜치에 커밋하고 PR에서는 `https://github.com/MOON-HJ/GithubSearch/blob/<sha>/ai/work/<id>/evidence/<화면>.png?raw=true`처럼 커밋 sha로 참조한다.
3. `doc-writer`로 README와 `DEVELOPMENT.md`를 갱신한다. 갱신 시점: 이슈 PR마다 README 5·7번과 DEVELOPMENT 3번, 화면·흐름이 바뀌면 README 2~4번, 구조가 바뀌면 DEVELOPMENT 1·2번(구조도 포함).
4. 이슈 완료 기준: `verifier`가 `- [ ] ` 항목마다 pass/fail/unverified와 근거를 돌려준다. pass만 `- [x]`로 바꿔 `gh issue edit <n> --body-file <파일>`로 올리고, 바뀐 줄이 체크박스뿐인지 diff로 확인한다(사람 확인 없이 함). `(수동)`·근거 없음·코드만 읽은 항목은 체크하지 않고 이유를 PR 본문에 쓴다. fail이면 `tdd`로 되돌린다.
5. "이 작업을 왜 하나요?"를 묻는다. 이슈·`requirements.md`에서 후보 2~3개를 주고 직접 입력도 받는다.
6. `pr-writer`가 PR 제목과 본문 5개 섹션(작업내용 `Closes #<id>`, 배경·결정 이유(배경은 "(사람 답변)"), 작업해결 방법(Mermaid 도식 또는 "도식 생략: <이유>", 읽는 순서, 리뷰어가 볼 곳), 결과물, 테스트 실행 결과)을 본문 파일에 쓴다. 라벨은 연결 이슈 라벨(`gh issue view <n> --json labels -q '.labels[].name'`)과 같게 한다. 커밋 type과 라벨이 어긋나면 알린다.
7. 확인: PR 제목·본문, assignee·라벨, 체크리스트 결과, G6 자동 항목 판정, `unverified`를 보여주고 "① 진행: rebase, audit 커밋, push, PR 생성 ② 수정 요청"을 묻는다.
8. 진행: `main` 위로 rebase → `ai/audit.md` 하나만 담은 `docs: audit 기록 (#<id>)` 커밋을 맨 끝에 → push → `gh pr create --assignee @me --label <라벨> --body-file <파일>`(draft 아님). rebase 중 audit 충돌은 두 쪽 항목을 모두 남긴다.
9. CI는 백그라운드로 기다린다. CI가 실패하면 머지하지 않고 알린다. 고칠 때는 12단계의 커밋 순서(audit 커밋 풀기 → `fix:` 커밋 → audit 커밋 재생성 → 사람 확인 뒤 `--force-with-lease`)를 따른다.
10. 머지 전 셀프리뷰: PR diff(`git diff origin/main...HEAD`)를 렌즈별(correctness, concurrency, test-quality, requirements) `reviewer`로 병렬 검토하고 지적마다 `refuter`로 반증한다. 결과(생존·기각과 이유)를 `GATE_RESULT`로 남긴다.
11. 리뷰 코멘트: 생존 지적을 보여주고 PR 코멘트로 남길지 묻는다. 승인되면 `gh api repos/<owner>/<repo>/pulls/<n>/reviews`(`event: COMMENT`)로 지적마다 해당 줄에 인라인 코멘트(지적, 실패 시나리오, 제안)를 달고, 리뷰 본문에 기각한 지적과 이유를 적는다. 생존 지적이 없으면 그 사실을 PR 코멘트로 남긴다.
12. 사람 검토: 반영할 지적을 사람이 고를 때까지 멈춘다. 먼저 `git reset HEAD~1`로 audit 커밋을 푼다. 고른 지적은 `tdd` 규칙대로 Red → Green으로 고치고 지적마다 `fix:` 커밋(본문 첫 줄 `리뷰 지적: <요약>`)을 만든다. 맨 끝에 audit 커밋을 다시 만들고, 사람 확인 뒤 `--force-with-lease`로 push한다. PR 본문을 갱신하고 각 코멘트에 커밋 해시를 담아 답글을 단다.
13. 머지: CI가 최신 커밋에서 녹색이면 머지 여부를 묻고, 승인되면 G6을 `GATE_RESULT`로 남기고 `gh pr merge <n> --squash`.
14. G6: CI 녹색, PR 5개 섹션, 도식 또는 생략 이유, PR·이슈 assignee·같은 라벨, 완료 기준 체크, UI 변경 시 스크린샷, README 7개·DEVELOPMENT.md 5개 섹션 유지·명령·경로 일치, 크기 상한 이하, 머지 전 셀프리뷰 코멘트와 사람 검토, 사람 승인.
15. 러너 멈춤·기다리는 방법은 `tdd`와 같다. subagent가 `status: blocked|failed`를 돌려주면 사람에게 묻고 멈춘다.

금지: 사람 확인 없이 push·PR 생성·리뷰 코멘트·머지하지 않음. 셀프리뷰 코멘트와 사람 검토 전에 머지하지 않음. 작업 이유를 추정하지 않음. CI가 녹색이 아니면 머지하지 않음. 라벨을 새로 만들지 않음.
