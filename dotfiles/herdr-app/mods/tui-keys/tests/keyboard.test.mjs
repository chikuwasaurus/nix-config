import assert from "node:assert/strict";
import { registerHooks } from "node:module";
import test from "node:test";

const mock = { commands: [], range: null, total: 4, height: 4, pane: "p1" };
const hooks = registerHooks({
  resolve(specifier, context, nextResolve) {
    if (specifier !== "herdr") return nextResolve(specifier, context);
    return {
      url: "data:text/javascript," + encodeURIComponent(`
        export const focused = () => globalThis.herdrMock.focused();
        export const panes = () => globalThis.herdrMock.panes();
        export const terminals = () => globalThis.herdrMock.terminals();
        export const terminalRows = (_id, from, count) => globalThis.herdrMock.rows(from, count);
        export const run = (...args) => globalThis.herdrMock.run(...args);
      `),
      shortCircuit: true,
    };
  },
});
const { CopySession, copyMotion, rowCells, wordMotion } = await import("../copy.js");
hooks.deregister();
const {
  bindings, copyGuide, copyKeys, gotoBindings, gotoKeys, gotoSearchBindings, gotoSearchKeys,
  guideRows, guideScrollRow, helpBindings, helpKeys, helpSearchBindings, helpSearchKeys, keyName, listKeys,
  navigateGuide, navigateKeys, navigatePrefixBindings, prefixBindings, prefixGuide, prefixKey,
  resizeBindings, resizeKeys,
} = await import("../bindings.js");
const { adjacentGroup, destinations } = await import("../picker.js");

const fixtures = [
  { cells: [{ text: "日", wide: true }, { text: "é" }, { text: "👩‍💻", wide: true }, { text: "a" }], wrapped: true },
  { cells: [{ text: "b" }, { text: "." }, { text: "c" }, { text: " " }, { text: "d" }, { text: "" }] },
  { cells: Array.from({ length: 6 }, () => ({ text: "" })) },
  { cells: [{ text: "x" }, ...Array.from({ length: 5 }, () => ({ text: "" }))] },
];
const read = (row) => fixtures[row] && { ...fixtures[row], cells: rowCells(row, fixtures[row].cells) };
const coords = ({ row, col }) => ({ row, col });

globalThis.herdrMock = {
  focused: () => ({ pane: mock.pane, terminal: "t1", selection: mock.range }),
  panes: () => [{ pane: "p1", terminal: "t1", scroll: { len: mock.height, total: mock.total, offset: 0, from_bottom: 0 } }],
  terminals: () => [{ address: "t1", state: "live", rows: mock.height, cols: 6, selection: mock.range }],
  rows: (from, count) => ({ total: mock.total, rows: fixtures.slice(from, from + count) }),
  run(command, args) {
    mock.commands.push([command, args]);
    if (command === "terminal.clear_selection") mock.range = null;
    if (command !== "terminal.select") return;
    const start = args.at === "cursor" ? { row: 0, col: 0 } : coords(args.at);
    const end = coords(args.to ?? start);
    if (args.mode === "line") {
      const forwards = start.row <= end.row;
      start.col = forwards ? 0 : 5;
      end.col = forwards ? 5 : 0;
    }
    mock.range = { start, end };
  },
};

test("Prefix keys are unique and normalize physical and shifted characters", () => {
  assert.equal(prefixBindings.size, bindings.length);
  assert.equal(prefixBindings.get(prefixKey).action, "literal");
  assert.equal(prefixBindings.get("ctrl-b"), undefined);
  assert.equal(keyName({ key: "'", modifiers: { control: true } }), prefixKey);
  assert.equal(keyName({ key: "j", key_char: "∆", modifiers: { alt: true } }), "alt-j");
  assert.equal(keyName({ key: "/", modifiers: { shift: true } }), "?");
  assert.equal(keyName({ key: "?", key_char: "?", modifiers: { shift: true } }), "?");
  assert.equal(keyName({ key: "v", key_char: "V", modifiers: { shift: true } }), "V");
  assert.equal(keyName({ key: "tab", modifiers: { shift: true } }), "shift-tab");
  assert.equal(keyName({ key: "c", modifiers: { platform: true } }), null);
});

test("Guides list each routed key once and use the right labels for their mode", () => {
  const keys = (guide) => guide.flatMap((row) => row.keys ?? [row.key]).sort();
  const prefix = prefixGuide();
  assert.deepEqual(keys(prefix), [...prefixBindings.keys()].sort());
  assert.ok(guideRows(prefix).some((row) => row.key === "Alt+1–9" && row.search.includes("Alt+9")));
  assert.ok(guideRows(prefix).some((row) => row.key === "Shift+Tab"));
  assert.deepEqual([...listKeys.keys()], ["ctrl-p", "ctrl-n", "pageup", "pagedown", "ctrl-u", "ctrl-d", "home", "end"]);
  assert.ok([...listKeys.keys()].every((key) => !prefixBindings.has(key)));

  const navigate = navigateGuide(true);
  assert.deepEqual(keys(navigate), [...navigateKeys.keys()].sort());
  assert.deepEqual(keys(navigateGuide(false)), ["ctrl-'", "ctrl-[", "ctrl-n", "ctrl-p", "enter", "escape", "j", "k"]);
  assert.deepEqual(keys(prefixGuide([...navigatePrefixBindings.values()])), [...navigatePrefixBindings.keys()].sort());
  assert.ok([...navigatePrefixBindings.keys()].every((key) => !navigateKeys.has(key)));

  for (const [guide, routed] of [
    [resizeBindings, resizeKeys],
    [copyGuide(false), copyKeys],
    [copyGuide(true), copyKeys],
    [gotoBindings, gotoKeys],
    [gotoSearchBindings, gotoSearchKeys],
    [helpBindings, helpKeys],
    [helpSearchBindings, helpSearchKeys],
  ]) {
    assert.deepEqual(keys(guide), [...routed.keys()].sort());
  }
  assert.equal(copyGuide(false).find((row) => row.keys.includes("y")).label, "Exit Copy");
  assert.equal(copyGuide(true).find((row) => row.keys.includes("escape")).label, "Close key guide");
  assert.equal(copyGuide(false).find((row) => row.keys.includes("escape")).label, "Close key guide");
  assert.equal(copyKeys.get("?").action, "guide");
  assert.equal(copyKeys.get("/").action, "search");
  assert.equal(gotoSearchKeys.has("j"), false);
  assert.equal(helpSearchKeys.has("home"), false);
});

test("Guide scrolling finds the next clipped row even when rows wrap", () => {
  const heights = [24, 72, 24, 24, 72, 24];
  assert.equal(guideScrollRow(heights, 0, 120, "ctrl-n"), 3);
  assert.equal(guideScrollRow(heights, 24, 120, "ctrl-n"), 4);
  assert.equal(guideScrollRow(heights, 96, 120, "ctrl-p"), 1);
  assert.equal(guideScrollRow(heights, 36, 120, "ctrl-p"), 1);
  assert.equal(guideScrollRow(heights, 0, 120, "ctrl-p"), 0);
  assert.equal(guideScrollRow(heights, 120, 120, "ctrl-n"), 5);
});

test("Cell motions preserve whole graphemes and traverse wrapped rows", () => {
  const frame = { total: 4, height: 4 };
  assert.deepEqual(read(0).cells.map(({ col }) => col), [0, 2, 3, 5]);
  assert.deepEqual(coords(copyMotion(read, frame, { row: 0, col: 2 }, "l", 2)), { row: 0, col: 3 });
  assert.deepEqual(coords(copyMotion(read, frame, { row: 0, col: 5 }, "h", 5)), { row: 0, col: 3 });
  assert.deepEqual(coords(wordMotion(read, 4, { row: 0, col: 5 }, "e")), { row: 1, col: 0 });
  assert.deepEqual(coords(wordMotion(read, 4, { row: 0, col: 5 }, "w")), { row: 1, col: 1 });
  assert.deepEqual(coords(wordMotion(read, 4, { row: 0, col: 5 }, "W")), { row: 1, col: 4 });
  assert.deepEqual(coords(wordMotion(read, 4, { row: 1, col: 0 }, "b")), { row: 0, col: 0 });
  assert.deepEqual(copyMotion(read, frame, { row: 0, col: 2 }, "}", 2), { row: 2, col: 0 });
  assert.deepEqual(coords(copyMotion(read, frame, { row: 0, col: 3 }, "pagedown", 3)), { row: 2, col: 3 });
});

test("Copy validates its target and range and clears its own selection", async () => {
  const sync = async () => {};
  const copy = new CopySession({ pane: "p1", terminal: "t1" });
  assert.equal(await copy.start(sync), true);
  assert.equal(await copy.apply("y", sync), "exit");
  assert.equal(mock.commands.some(([name]) => name === "terminal.copy"), false);

  await copy.apply("V", sync);
  await copy.apply("j", sync);
  assert.deepEqual(mock.range, { start: { row: 0, col: 0 }, end: { row: 1, col: 5 } });
  await copy.apply("escape", sync);
  assert.deepEqual(mock.range, { start: { row: 1, col: 0 }, end: { row: 1, col: 0 } });
  await copy.apply("v", sync);
  await copy.apply("l", sync);
  assert.equal(await copy.apply("enter", sync), "exit");
  assert.equal(mock.commands.at(-1)[0], "terminal.copy");

  mock.total++;
  assert.equal(copy.valid(copy.frame()), true);
  mock.pane = "p2";
  assert.equal(await copy.apply("y", sync), "invalid");
  copy.close();
  assert.equal(mock.commands.at(-2)[0], "terminal.clear_selection");
  assert.deepEqual(mock.commands.at(-1), ["terminal.scroll", { terminal: "t1", lines: 1 }]);
  assert.equal(mock.range, null);
});

test("Copy refuses a stale range following history loss or a resize", async () => {
  Object.assign(mock, { pane: "p1", total: 4, height: 4, commands: [], range: null });
  const sync = async () => {};
  const copy = new CopySession({ pane: "p1", terminal: "t1" });
  assert.equal(await copy.start(sync), true);
  await copy.apply("v", sync);
  mock.total = 3;
  assert.equal(await copy.apply("y", sync), "invalid");
  mock.total = 4;
  mock.height = 3;
  assert.equal(await copy.apply("y", sync), "invalid");
  assert.equal(mock.commands.some(([name]) => name === "terminal.copy"), false);
});

test("Goto groups split panes by Space and filters by agent status and path", () => {
  const spaces = [
    { id: "s1", name: "One", tabs: [{ id: "tab1", name: "A" }] },
    { id: "s2", name: "Two", machine: "remote", tabs: [{ id: "tab2", name: "B" }] },
  ];
  const panes = [
    { pane: "p1", tab: "tab1", terminal: "t1", title: "shell" },
    { pane: "p2", tab: "tab1", terminal: "t2", name: "Agent", cwd: "/tmp/日本語" },
    { pane: "p3", tab: "tab2", terminal: "t3", title: "shell" },
  ];
  const agents = [{ address: "t2", status: "blocked" }];
  const terminals = panes.map(({ terminal }) => ({ address: terminal, state: "live" }));
  const rows = destinations(spaces, panes, agents, terminals, "", null);
  assert.deepEqual(rows.map(({ id }) => id), ["p1", "p2", "p3"]);
  assert.equal(adjacentGroup(rows, 0, true), 2);
  assert.equal(adjacentGroup(rows, 2, false), 0);
  assert.deepEqual(destinations(spaces, panes, agents, terminals, "日本語", "blocked").map(({ id }) => id), ["p2"]);
});
