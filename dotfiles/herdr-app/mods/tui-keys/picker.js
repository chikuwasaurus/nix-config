export const statusKeys = { b: "blocked", w: "working", i: "idle", d: "done" };

export function destinations(spaces, panes, agents, terminals, query, status) {
  const needle = query.trim().toLowerCase();
  const agentByTerminal = new Map(agents.map((agent) => [agent.address, agent]));
  const panesByTab = Map.groupBy(panes.filter((pane) => pane.terminal), (pane) => pane.tab);
  const terminalByAddress = new Map(terminals.map((terminal) => [terminal.address, terminal]));
  const rows = [];
  for (const space of spaces) {
    for (const tab of space.tabs) {
      for (const pane of panesByTab.get(tab.id) ?? []) {
        const terminal = terminalByAddress.get(pane.terminal);
        if (terminal?.state !== "live") continue;
        const agent = agentByTerminal.get(pane.terminal);
        if (status && agent?.status !== status) continue;
        const program = agent?.program?.name || pane.program?.name;
        const name = pane.name || pane.title || program || pane.terminal;
        const search = [name, program, agent?.app, pane.title, tab.name, space.name, space.machine, pane.branch, pane.cwd];
        if (needle && !search.some((part) => part?.toLowerCase().includes(needle))) continue;
        rows.push({
          id: pane.pane,
          space: space.id,
          group: space.machine ? `${space.machine} / ${space.name}` : space.name,
          tab: tab.name,
          label: name,
          status: agent?.status,
          detail: [pane.branch, pane.cwd].filter(Boolean).join(" · "),
          action: ["pane.focus", { pane: pane.pane }],
        });
      }
    }
  }
  return rows;
}

export function adjacentGroup(rows, index, forward) {
  const group = rows[index]?.space;
  if (!group) return index;
  let next = index;
  const step = forward ? 1 : -1;
  while (rows[next]?.space === group) next += step;
  if (!rows[next]) return index;
  if (!forward) {
    while (rows[next - 1]?.space === rows[next].space) next--;
  }
  return next;
}
