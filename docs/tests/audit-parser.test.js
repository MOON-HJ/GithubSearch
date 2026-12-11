import assert from "node:assert/strict";
import { test } from "node:test";
import { filterEntries, parseAudit, resolveSource } from "../audit-parser.js";

const sample = `# Audit Log

## Decision Recorded
**Timestamp**: 2026-12-10T10:01:42Z
**Issue**: #1
**Event**: DECISION_RECORDED
**Decision**: SwiftUI 사용
**Options**: A / B / C

---

## Human Input
**Timestamp**: 2026-12-10T10:05:00Z
**Issue**: 7
**Event**: HUMAN_INPUT
**User Input**:

첫 줄
**굵게**: 필드처럼 보이는 줄

- 목록
---
구분선처럼 보이는 줄

---

## Gate Result 정정
**Timestamp**: 2026-12-10T11:00:00Z
**Issue**: unassigned
**Gate**: G4
**Result**: fail
**Evidence**: 빌드 실패

---
`;

test("항목마다 제목·시각·이슈·이벤트를 읽는다", () => {
  const entries = parseAudit(sample);

  assert.equal(entries.length, 3);
  assert.deepEqual(
    entries.map(({ title, timestamp, issue, event }) => ({ title, timestamp, issue, event })),
    [
      { title: "Decision Recorded", timestamp: "2026-12-10T10:01:42Z", issue: "1", event: "DECISION_RECORDED" },
      { title: "Human Input", timestamp: "2026-12-10T10:05:00Z", issue: "7", event: "HUMAN_INPUT" },
      { title: "Gate Result 정정", timestamp: "2026-12-10T11:00:00Z", issue: "unassigned", event: "GATE_RESULT" },
    ],
  );
});

test("한 줄 필드는 이름·값 순서대로 남긴다", () => {
  const [decision] = parseAudit(sample);

  assert.deepEqual(decision.fields, [
    { name: "Decision", value: "SwiftUI 사용" },
    { name: "Options", value: "A / B / C" },
  ]);
});

test("값이 빈 필드 뒤의 여러 줄은 항목 끝까지 그 필드 값이다", () => {
  const human = parseAudit(sample)[1];

  assert.deepEqual(human.fields, [
    {
      name: "User Input",
      value: "첫 줄\n**굵게**: 필드처럼 보이는 줄\n\n- 목록\n---\n구분선처럼 보이는 줄",
    },
  ]);
});

test("Event가 없으면 제목으로 종류를 정하고, 모르는 제목은 OTHER", () => {
  const entries = parseAudit("## Agent Output\n**Timestamp**: t\n\n---\n\n## 메모\n**Timestamp**: t\n");

  assert.deepEqual(entries.map((entry) => entry.event), ["AGENT_OUTPUT", "OTHER"]);
});

test("이슈가 없으면 unassigned, 빈 입력은 빈 목록", () => {
  assert.equal(parseAudit("## Decision Recorded\n**Timestamp**: t\n")[0].issue, "unassigned");
  assert.deepEqual(parseAudit(""), []);
  assert.deepEqual(parseAudit("# Audit Log\n\n"), []);
});

test("필터는 검색어·이벤트·이슈·결과를 모두 만족하는 항목만 남긴다", () => {
  const entries = parseAudit(sample);

  assert.deepEqual(filterEntries(entries, { query: "swiftui" }).map((e) => e.title), ["Decision Recorded"]);
  assert.deepEqual(filterEntries(entries, { query: "필드처럼" }).map((e) => e.title), ["Human Input"]);
  assert.deepEqual(filterEntries(entries, { events: ["GATE_RESULT", "HUMAN_INPUT"] }).map((e) => e.title), [
    "Human Input",
    "Gate Result 정정",
  ]);
  assert.deepEqual(filterEntries(entries, { issue: "1" }).map((e) => e.title), ["Decision Recorded"]);
  assert.deepEqual(filterEntries(entries, { result: "fail" }).map((e) => e.title), ["Gate Result 정정"]);
  assert.equal(filterEntries(entries, {}).length, 3);
});

test("원본 주소는 http·https와 상대 경로만 받고, 그 밖은 기본 주소로 돌린다", () => {
  const base = "https://moon-hj.github.io/GithubSearch/";
  const fallback = "https://raw.githubusercontent.com/MOON-HJ/GithubSearch/main/ai/audit.md";
  assert.equal(resolveSource(null, base, fallback), fallback);
  assert.equal(resolveSource("", base, fallback), fallback);
  assert.equal(resolveSource("javascript:alert(1)", base, fallback), fallback);
  assert.equal(resolveSource("data:text/plain,x", base, fallback), fallback);
  assert.equal(resolveSource("/ai/audit.md", "http://127.0.0.1:8765/docs/", fallback), "http://127.0.0.1:8765/ai/audit.md");
  assert.equal(resolveSource("https://example.com/a.md", base, fallback), "https://example.com/a.md");
});

test("종류를 하나도 고르지 않으면 아무 항목도 남기지 않는다", () => {
  const entries = parseAudit(sample);
  assert.equal(filterEntries(entries, { events: [] }).length, 0);
  assert.equal(filterEntries(entries, {}).length, entries.length);
});
