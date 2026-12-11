const FIELD = /^\*\*([^*]+)\*\*:[ \t]?(.*)$/;
const CORE_FIELDS = new Set(["Timestamp", "Issue", "Event"]);
const TITLE_EVENTS = [
  [/^Decision/i, "DECISION_RECORDED"],
  [/^Gate/i, "GATE_RESULT"],
  [/^Human/i, "HUMAN_INPUT"],
  [/^Agent/i, "AGENT_OUTPUT"],
];

export function parseAudit(text) {
  const entries = [];
  let current = null;
  let lastNonBlank = "";

  for (const line of text.split(/\r?\n/)) {
    const startsEntry = line.startsWith("## ") && (current === null || lastNonBlank === "---");
    if (startsEntry) {
      if (current) entries.push(finish(current));
      current = { title: line.slice(3).trim(), core: {}, fields: [], block: null };
    } else if (current) {
      addLine(current, line);
    }
    if (line.trim() !== "") lastNonBlank = line.trim();
  }
  if (current) entries.push(finish(current));
  return entries;
}

function addLine(entry, line) {
  if (entry.block) {
    entry.block.lines.push(line);
    return;
  }
  const match = line.match(FIELD);
  if (match) {
    const [, name, value] = match;
    if (CORE_FIELDS.has(name)) {
      entry.core[name] = value.trim();
    } else if (value.trim() === "") {
      entry.block = { name, lines: [] };
    } else {
      entry.fields.push({ name, value: value.trim() });
    }
    return;
  }
  const last = entry.fields[entry.fields.length - 1];
  if (last && line.trim() !== "" && line.trim() !== "---") last.value += `\n${line}`;
}

function finish(entry) {
  const fields = [...entry.fields];
  if (entry.block) {
    const lines = [...entry.block.lines];
    trimBlankEdges(lines);
    if (lines[lines.length - 1]?.trim() === "---") lines.pop();
    trimBlankEdges(lines);
    fields.push({ name: entry.block.name, value: lines.join("\n") });
  }
  return {
    title: entry.title,
    timestamp: entry.core.Timestamp ?? "",
    issue: normalizeIssue(entry.core.Issue),
    event: entry.core.Event || eventFromTitle(entry.title),
    fields,
  };
}

function trimBlankEdges(lines) {
  while (lines.length && lines[0].trim() === "") lines.shift();
  while (lines.length && lines[lines.length - 1].trim() === "") lines.pop();
}

function normalizeIssue(issue) {
  const value = (issue ?? "").replace(/^#/, "").trim();
  return value === "" ? "unassigned" : value;
}

function eventFromTitle(title) {
  return TITLE_EVENTS.find(([pattern]) => pattern.test(title))?.[1] ?? "OTHER";
}

export function fieldValue(entry, name) {
  return entry.fields.find((field) => field.name === name)?.value ?? "";
}

export function filterEntries(entries, { query = "", events = [], issue = "", result = "" } = {}) {
  const needle = query.trim().toLowerCase();
  return entries.filter((entry) => {
    if (events.length && !events.includes(entry.event)) return false;
    if (issue && entry.issue !== issue) return false;
    if (result && fieldValue(entry, "Result").split(/\s/)[0].toLowerCase() !== result.toLowerCase()) return false;
    if (!needle) return true;
    const haystack = [entry.title, entry.timestamp, entry.issue, entry.event, ...entry.fields.map((f) => `${f.name} ${f.value}`)];
    return haystack.join("\n").toLowerCase().includes(needle);
  });
}

export function resolveSource(param, base, fallback) {
  if (!param) return fallback;
  try {
    const url = new URL(param, base);
    return url.protocol === "http:" || url.protocol === "https:" ? url.href : fallback;
  } catch {
    return fallback;
  }
}
