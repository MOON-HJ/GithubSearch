import { fieldValue, filterEntries, parseAudit, resolveSource } from "./audit-parser.js";

const DEFAULT_SOURCE = "https://raw.githubusercontent.com/MOON-HJ/GithubSearch/main/ai/audit.md";
const EVENT_LABELS = {
  HUMAN_INPUT: "사람 입력",
  AGENT_OUTPUT: "AI 작업",
  DECISION_RECORDED: "결정",
  GATE_RESULT: "검증",
  OTHER: "기타",
};
const HEADLINE_FIELDS = {
  HUMAN_INPUT: "User Input",
  AGENT_OUTPUT: "Agent Output",
  DECISION_RECORDED: "Decision",
};
const KST = new Intl.DateTimeFormat("ko-KR", {
  timeZone: "Asia/Seoul",
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
  hour: "2-digit",
  minute: "2-digit",
  hourCycle: "h23",
});

const source = resolveSource(new URLSearchParams(location.search).get("src"), location.href, DEFAULT_SOURCE);
const $ = (id) => document.getElementById(id);
let entries = [];
const openEntries = new Set();

function element(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function kstParts(timestamp) {
  const date = new Date(timestamp);
  if (Number.isNaN(date.getTime())) return { day: "시각 없음", time: "" };
  const parts = Object.fromEntries(KST.formatToParts(date).map((part) => [part.type, part.value]));
  return { day: `${parts.year}-${parts.month}-${parts.day}`, time: `${parts.hour}:${parts.minute}` };
}

function headline(entry) {
  if (entry.event === "GATE_RESULT") {
    return `${fieldValue(entry, "Gate")} · ${fieldValue(entry, "Result")}`;
  }
  const name = HEADLINE_FIELDS[entry.event];
  const value = name ? fieldValue(entry, name) : entry.fields[0]?.value ?? "";
  const firstLine = value.split("\n").find((line) => line.trim() !== "") ?? entry.title;
  return firstLine.length > 160 ? `${firstLine.slice(0, 160)}…` : firstLine;
}

function renderEntry(entry) {
  const item = element("li", `entry e-${entry.event}`);
  const details = element("details");
  details.open = openEntries.has(entry);
  details.addEventListener("toggle", () => {
    if (details.open) openEntries.add(entry);
    else openEntries.delete(entry);
  });
  const summary = element("summary");
  const meta = element("div", "meta");
  const isFail = entry.event === "GATE_RESULT" && /^fail/i.test(fieldValue(entry, "Result"));
  meta.append(
    element("span", isFail ? "badge fail" : "badge", EVENT_LABELS[entry.event] ?? entry.event),
    element("span", "", kstParts(entry.timestamp).time),
    element("span", "", entry.issue === "unassigned" ? "이슈 없음" : `#${entry.issue}`),
    element("span", "", entry.title),
  );
  summary.append(meta, element("span", "headline", headline(entry)));

  const fields = element("dl", "fields");
  for (const field of entry.fields) {
    fields.append(element("dt", "", field.name), element("dd", "", field.value));
  }
  fields.append(element("dt", "", "Timestamp"), element("dd", "", entry.timestamp));
  details.append(summary, fields);
  item.append(details);
  return item;
}

function selectedEvents() {
  return [...document.querySelectorAll("#event-filters input:checked")].map((input) => input.value);
}

function render() {
  const visible = filterEntries(entries, {
    query: $("query").value,
    events: selectedEvents(),
    issue: $("issue").value,
    result: $("result").value,
  });
  const ordered = $("order").value === "asc" ? visible : [...visible].reverse();

  const timeline = $("timeline");
  timeline.replaceChildren();
  let list = null;
  let currentDay = null;
  for (const entry of ordered) {
    const { day } = kstParts(entry.timestamp);
    if (day !== currentDay) {
      currentDay = day;
      timeline.append(element("h2", "day", day));
      list = element("ol", "entries");
      timeline.append(list);
    }
    list.append(renderEntry(entry));
  }
  $("summary").textContent = `${entries.length}건 중 ${visible.length}건 표시`;
}

function buildFilters() {
  const counts = {};
  for (const entry of entries) counts[entry.event] = (counts[entry.event] ?? 0) + 1;
  const filters = $("event-filters");
  filters.replaceChildren();
  for (const [event, label] of Object.entries(EVENT_LABELS)) {
    const wrapper = element("label");
    const input = element("input");
    input.type = "checkbox";
    input.value = event;
    input.checked = true;
    input.addEventListener("change", render);
    wrapper.append(input, ` ${label} (${counts[event] ?? 0})`);
    filters.append(wrapper);
  }

  const issues = [...new Set(entries.map((entry) => entry.issue))].sort((a, b) => {
    const [x, y] = [Number(a), Number(b)];
    if (Number.isNaN(x) || Number.isNaN(y)) return Number.isNaN(x) - Number.isNaN(y);
    return x - y;
  });
  const select = $("issue");
  const previous = select.value;
  select.replaceChildren(element("option", "", "전체"));
  select.firstChild.value = "";
  for (const issue of issues) {
    const option = element("option", "", issue === "unassigned" ? "이슈 없음" : `#${issue}`);
    option.value = issue;
    select.append(option);
  }
  select.value = issues.includes(previous) ? previous : "";
}

async function load() {
  $("status").textContent = "불러오는 중…";
  $("status").classList.remove("error");
  try {
    const response = await fetch(source, { cache: "no-store" });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    entries = parseAudit(await response.text());
    openEntries.clear();
    buildFilters();
    render();
    $("status").textContent = `${new Date().toLocaleString("ko-KR")}에 불러옴`;
  } catch (error) {
    $("status").textContent = `불러오지 못했습니다(${error.message}). 다시 불러오기를 눌러 주세요.`;
    $("status").classList.add("error");
  }
}

function setAllOpen(open) {
  for (const details of document.querySelectorAll("#timeline details")) details.open = open;
}

$("source-link").href = source;
$("source-link").textContent = source;
$("reload").addEventListener("click", load);
$("query").addEventListener("input", render);
for (const id of ["issue", "result", "order"]) $(id).addEventListener("change", render);
$("expand-all").addEventListener("click", () => setAllOpen(true));
$("collapse-all").addEventListener("click", () => setAllOpen(false));
load();
