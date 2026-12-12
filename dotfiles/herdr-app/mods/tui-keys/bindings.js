export const prefixKey = "ctrl-'";

export const directions = {
  h: "left",
  j: "down",
  k: "up",
  l: "right",
};

export const directionKeys = { ...directions, left: "left", down: "down", up: "up", right: "right" };
export const pageSteps = { pageup: -1, pagedown: 1, "ctrl-b": -1, "ctrl-f": 1, "ctrl-u": -0.5, "ctrl-d": 0.5 };
export const statusKeys = { b: "blocked", w: "working", i: "idle", d: "done" };

const numbered = (modifier, description, command, action) =>
  Array.from({ length: 9 }, (_, i) => {
    const index = i + 1;
    return {
      key: modifier + index,
      label: `${description} ${index}`,
      command,
      args: { index },
      action,
    };
  });

const command = (key, label, name, args = {}) => ({ key, label, command: name, args });
const action = (key, label, name, args = {}) => ({ key, label, action: name, args });

export const bindings = [
  command("c", "New tab", "tab.new"),
  command("v", "Split right", "pane.split", { direction: "right" }),
  command("-", "Split down", "pane.split", { direction: "down" }),
  action("w", "Navigate spaces and panes", "navigate"),
  action("r", "Resize pane", "resize"),
  action("[", "Copy mode", "copy"),
  action("g", "Go to pane or agent", "goto"),
  command("n", "Next tab", "tab.next"),
  command("p", "Previous tab", "tab.prev"),
  ...Object.entries(directions).map(([key, direction]) =>
    command(key, `Focus pane ${direction}`, "pane.go", { direction })),
  ...Object.entries(directions).map(([key, direction]) =>
    command(key.toUpperCase(), `Swap pane ${direction}`, "pane.swap", { direction })),
  action("tab", "Next pane", "cycle", { by: 1 }),
  action("shift-tab", "Previous pane", "cycle", { by: -1 }),
  command("z", "Toggle pane zoom", "pane.zoom"),
  command("P", "Rename pane", "pane.rename"),
  command("x", "Close pane", "pane.close"),
  command("T", "Rename tab", "tab.rename"),
  command("X", "Close tab", "tab.close"),
  command("alt-n", "Move tab right", "tab.move", { by: 1 }),
  command("alt-p", "Move tab left", "tab.move", { by: -1 }),
  ...numbered("", "Tab", "tab.select", "selectTab"),
  command("N", "New space", "space.new"),
  command("W", "Rename space", "space.rename"),
  command("D", "Close space", "space.close"),
  command(".", "Next space", "space.next"),
  command(",", "Previous space", "space.prev"),
  action("ctrl-j", "Move space down", "moveSpace", { by: 1 }),
  action("ctrl-k", "Move space up", "moveSpace", { by: -1 }),
  ...numbered("alt-", "Space", "space.select", "selectSpace"),
  action("o", "Go to agent needing attention", "attention"),
  action("G", "New worktree", "worktree"),
  action("alt-g", "Open lazygit", "popup", { program: "lazygit" }),
  action("alt-d", "Open Git diff in hunk", "popup", { program: "hunk", argv: ["diff"] }),
  action("alt-y", "Open yazi", "popup", { program: "yazi" }),
  action("alt-s", "Open scooter", "popup", { program: "scooter" }),
  command("s", "Settings", "app.settings"),
  command("b", "Toggle sidebar", "layout.toggle", { id: "sidebar" }),
  command("q", "Close window, keep terminals running", "window.close"),
  action("?", "Search keybinding help", "help"),
  action(prefixKey, "Send literal prefix", "literal"),
  action("escape", "Cancel prefix", "cancel"),
];

export const prefixBindings = new Map(bindings.map((binding) => [binding.key, binding]));

const group = (keys, label, action, display) => ({ keys, label, action, display });
const keyMap = (groups) => new Map(groups.flatMap((binding) =>
  binding.keys.map((key) => [key, binding])));

const keyLabels = {
  backspace: "Backspace", enter: "Enter", escape: "Esc", home: "Home", end: "End",
  pageup: "PgUp", pagedown: "PgDn", space: "Space", tab: "Tab",
  left: "←", down: "↓", up: "↑", right: "→",
};

export function formatKey(key) {
  if (/^[A-Z]$/.test(key)) return `Shift+${key.toLowerCase()}`;
  return key.replace(/^(?:(?:ctrl|alt|shift)-)+/, (modifiers) =>
    modifiers.replace(/(ctrl|alt|shift)-/g, (_, modifier) =>
      `${modifier[0].toUpperCase()}${modifier.slice(1)}+`))
    .replace(/[^+]+$/, (base) => keyLabels[base] ?? base);
}

export function guideRows(groups) {
  return groups.map(({ keys, key, label, display }) => {
    const allKeys = keys ?? [key];
    const formatted = allKeys.map(formatKey);
    return { key: display ?? formatted.join(" / "), label, search: [...allKeys, ...formatted].join(" ") };
  });
}

export function prefixGuide(entries = bindings) {
  const rows = entries.filter(({ args }) => !args?.index);
  for (const [action, label] of [["selectTab", "Select Tab by number"], ["selectSpace", "Select Space by number"]]) {
    const keys = entries.filter((binding) => binding.action === action).map(({ key }) => key);
    if (keys.length) {
      const display = `${formatKey(keys[0])}–${keys.at(-1).at(-1)}`;
      rows.push(group(keys, label, action, display));
    }
  }
  return rows;
}

export const listBindings = [
  group(["ctrl-p", "ctrl-n"], "Scroll up / down a row", "scroll"),
  group(["pageup", "pagedown"], "Scroll up / down a page", "scroll"),
  group(["ctrl-u", "ctrl-d"], "Scroll up / down half a page", "scroll"),
  group(["home", "end"], "Jump to the first / last guide row", "scroll"),
];
export const listKeys = keyMap(listBindings);

export function guideScrollRow(heights, top, viewport, key) {
  if (key === "home") return 0;
  if (key === "end") return heights.length - 1;

  const pages = pageSteps[key] ?? 0;
  const up = pages < 0 || key === "ctrl-p";
  const edge = top + (up ? 0 : viewport);
  const target = edge + pages * viewport;
  const tolerance = 0.01;
  let bottom = 0;
  let previous = 0;
  for (const [index, height] of heights.entries()) {
    const start = bottom;
    bottom += height;
    if (up && start > target + tolerance) return previous;
    if (up && start < edge - tolerance) previous = index;
    if (!up && bottom > edge + tolerance && bottom >= target - tolerance) return index;
  }
  return up ? previous : heights.length - 1;
}

export const navigateBindings = [
  group(["k", "ctrl-p"], "Preview previous Space", "previewPrevious"),
  group(["j", "ctrl-n"], "Preview next Space", "previewNext"),
  group(["enter"], "Confirm Space", "confirm"),
  group(["escape", "ctrl-[", prefixKey], "Cancel Space preview", "cancel"),
  group(["h", "left"], "Focus pane left", "left"),
  group(["l", "right"], "Focus pane right", "right"),
  group(bindings.filter(({ action }) => action === "cycle").map(({ key }) => key), "Focus next / previous pane and exit", "cycle"),
  group(Array.from({ length: 9 }, (_, i) => String(i + 1)), "Select Space directly", "select", "1–9"),
];
export const navigateKeys = keyMap(navigateBindings);
export const navigatePrefixBindings = new Map(bindings
  .filter(({ key, command }) => !navigateKeys.has(key) && command !== "pane.go")
  .map((binding) => [binding.key, binding]));
export const previewActions = new Set(["previewPrevious", "previewNext", "confirm", "cancel"]);
export const navigateGuide = (canRunActions) =>
  navigateBindings.filter(({ action }) => canRunActions || previewActions.has(action));

export const resizeBindings = [
  group(Object.keys(directionKeys), "Move the divider left / down / up / right", "move", "h/j/k/l · ←/↓/↑/→"),
  group(["escape", "enter", "r"], "Exit Resize", "exit"),
];
export const resizeKeys = keyMap(resizeBindings);

export const copyBindings = [
  group(Object.keys(directionKeys), "Move by cell or row", "motion", "h/j/k/l · ←/↓/↑/→"),
  group(["v", "space"], "Select characters", "character"),
  group(["V"], "Select lines", "line"),
  group(["y", "enter"], "Copy selection and exit", "copy"),
  group(["escape"], "Clear selection or exit Copy", "escape"),
  group(["q"], "Exit Copy", "exit"),
  group(["/"], "Exit Copy and open Find", "search"),
  group(["?"], "Show key guide", "guide"),
  group([prefixKey], "Open Prefix", "prefix"),
  group(["w", "b", "e"], "Next word / previous word / end of word", "motion"),
  group(["W", "B", "E"], "Same motions by whitespace-delimited word", "motion", "Shift+w/b/e"),
  group(["{", "}"], "Previous / next paragraph", "motion"),
  group(["0", "home"], "Start of row", "motion"),
  group(["^"], "First nonblank cell in row", "motion"),
  group(["$", "end"], "End of row", "motion"),
  group(["g", "G"], "Top / bottom of history", "motion"),
  group(Object.keys(pageSteps).filter((key) => Math.abs(pageSteps[key]) === 1), "Previous / next page", "motion",
    "PgUp/PgDn · Ctrl+b/f"),
  group(Object.keys(pageSteps).filter((key) => Math.abs(pageSteps[key]) === 0.5), "Previous / next half page", "motion"),
];
export const copyKeys = keyMap(copyBindings);
export function copyGuide(selecting) {
  return copyBindings.flatMap((binding) => {
    if (binding.action === "escape") return [{ ...binding, label: "Close key guide" }];
    if (!selecting && binding.action === "copy") {
      const keys = [...copyKeys.get("q").keys, ...binding.keys];
      return [group(keys, "Exit Copy", "exit")];
    }
    return !selecting && binding.action === "exit" ? [] : [binding];
  });
}

const pickerMovement = (editing) => [
  group(editing ? ["up", "ctrl-p"] : ["k", "up", "ctrl-p"], "Select previous result", "previous"),
  group(editing ? ["down", "ctrl-n"] : ["j", "down", "ctrl-n"], "Select next result", "next"),
  group(["enter"], "Go to selected pane", "accept"),
];
export const gotoBindings = [
  ...pickerMovement(false),
  group(["escape"], "Close Goto", "close"),
  group(["/"], "Search panes", "search"),
  group(["left", "right"], "Select previous / next Space group", "group"),
  group(["home"], "Select first result", "first"),
  group(["end", "G"], "Select last result", "last"),
  ...Object.entries(statusKeys).map(([key, status]) => group([key], `Filter ${status} agents`, "filter")),
  group(["a"], "Clear search and status filter", "filter"),
  group(["backspace"], "Clear status filter", "filter"),
];
export const gotoSearchBindings = [
  ...pickerMovement(true),
  group(["escape"], "Stop editing the search", "stopSearch"),
];
export const gotoKeys = keyMap(gotoBindings);
export const gotoSearchKeys = keyMap(gotoSearchBindings);

export const helpBindings = [
  group(["/"], "Filter keybindings", "search"),
  group(["escape"], "Close Help", "close"),
  ...listBindings,
];
export const helpSearchBindings = [
  group(["ctrl-u"], "Clear the filter text", "clear"),
  group(["escape"], "Stop editing the filter", "stopSearch"),
];
export const helpKeys = keyMap(helpBindings);
export const helpSearchKeys = keyMap(helpSearchBindings);

const shifted = { "/": "?", "4": "$", "6": "^", "[": "{", "]": "}" };

export function keyName({ key, key_char: char, modifiers: m }) {
  if (m.platform || m.function) return null;
  if (["ctrl", "control", "alt", "shift", "cmd", "super", "fn"].includes(key)) return null;
  if (m.control || m.alt) {
    const mods = [m.control && "ctrl", m.alt && "alt", m.shift && "shift"].filter(Boolean);
    return [...mods, key].join("-");
  }
  if (key === "space" || char === " ") return "space";
  if (m.shift) {
    if (key === "tab") return "shift-tab";
    if (char && char !== key) return char;
    return shifted[key] ?? (key.length === 1 ? key.toUpperCase() : `shift-${key}`);
  }
  return char ?? key;
}
