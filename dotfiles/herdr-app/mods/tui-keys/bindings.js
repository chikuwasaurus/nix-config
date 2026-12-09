export const prefixKey = "ctrl-'";

export const directions = {
  h: "left",
  j: "down",
  k: "up",
  l: "right",
};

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
  command("ctrl-n", "Move tab right", "tab.move", { by: 1 }),
  command("ctrl-p", "Move tab left", "tab.move", { by: -1 }),
  ...numbered("", "Tab", "tab.select", "selectTab"),
  command("N", "New space", "space.new"),
  command("W", "Rename space", "space.rename"),
  command("D", "Close space", "space.close"),
  command("alt-j", "Next space", "space.next"),
  command("alt-k", "Previous space", "space.prev"),
  action("ctrl-j", "Move space down", "moveSpace", { by: 1 }),
  action("ctrl-k", "Move space up", "moveSpace", { by: -1 }),
  ...numbered("alt-", "Space", "space.select", "selectSpace"),
  action("o", "Go to agent needing attention", "attention"),
  action("G", "New worktree", "worktree"),
  action("alt-g", "Open lazygit", "popup", { program: "lazygit" }),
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

export const navigateBindings = [
  ["j / k", "Next / previous space candidate"],
  ["h / l · ← / →", "Focus pane left / right"],
  ["Tab / Shift+Tab", "Cycle panes and exit"],
  ["1–9", "Select space directly"],
  ["Enter", "Confirm space"],
  ["Esc · Ctrl+[ · Ctrl+'", "Cancel space selection"],
];

export const resizeBindings = [
  ["h / j / k / l · arrows", "Move split divider"],
  ["Esc · Enter · r", "Exit resize mode"],
];

export const copyHelp = [
  ["h / j / k / l · arrows", "Move by cell or row"],
  ["w / b / e · W / B / E", "Move by word or whitespace-delimited word"],
  ["{ / }", "Move by paragraph"],
  ["0 / ^ / $ · Home / End", "Move within a row"],
  ["g / G", "Top / bottom of history"],
  ["Ctrl+b / Ctrl+f · PgUp / PgDn", "Move by page"],
  ["Ctrl+u / Ctrl+d", "Move by half page"],
  ["v · Space / V", "Select characters / lines"],
  ["y · Enter", "Copy selection and exit"],
  ["/ / ?", "Find in terminal"],
  ["Esc · q", "Clear selection or exit"],
];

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
