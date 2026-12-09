import { focused, panes, run, terminalRows, terminals } from "herdr";
import { directions } from "./bindings.js";

const wordSeparators = new Set(Array.from(`!"#$%&'()*+,-./:;<=>?@[\\]^` + "`{|}~"));
const blank = (text) => !text.trim();
const samePoint = (a, b) => a?.row === b?.row && a?.col === b?.col;
const sameRange = (a, b) => Boolean(a && b && samePoint(a.start, b.start) && samePoint(a.end, b.end));
const clamp = (value, max) => Math.max(0, Math.min(value, max));
const directionKeys = { ...directions, left: "left", right: "right", up: "up", down: "down" };
const pages = { pageup: -1, pagedown: 1, "ctrl-b": -1, "ctrl-f": 1, "ctrl-u": -0.5, "ctrl-d": 0.5 };

export function rowCells(row, cells) {
  let col = 0;
  return cells.map(({ text, wide }) => {
    const cell = { row, col, text };
    col += wide ? 2 : 1;
    return cell;
  });
}

function cellAt(cells, col) {
  return cells.findLast((cell) => cell.col <= col);
}

function wordClass(text, big) {
  if (blank(text)) return "space";
  return !big && wordSeparators.has(Array.from(text)[0]) ? "separator" : "word";
}

function* nearbyCells(read, total, cursor, backwards) {
  const step = backwards ? -1 : 1;
  for (let row = cursor.row; row >= 0 && row < total; row += step) {
    const line = read(row);
    if (!line) return;
    const { cells, wrapped } = line;
    if (backwards && row !== cursor.row && !wrapped) yield { text: " " };
    if (backwards) {
      for (let i = cells.length - 1; i >= 0; i--) {
        if (row !== cursor.row || cells[i].col < cursor.col) yield cells[i];
      }
    } else {
      for (const cell of cells) {
        if (row !== cursor.row || cell.col > cursor.col) yield cell;
      }
      if (!wrapped) yield { text: " " };
    }
  }
}

export function wordMotion(read, total, cursor, key) {
  const motion = key.toLowerCase();
  const big = key !== motion;
  const backwards = motion === "b";
  const current = wordClass(cellAt(read(cursor.row)?.cells ?? [], cursor.col)?.text ?? "", big);
  let kind = motion === "w" ? current : null;
  let last = null;
  for (const cell of nearbyCells(read, total, cursor, backwards)) {
    const next = wordClass(cell.text, big);
    if (motion === "w") {
      if (next !== "space" && next !== kind) return cell;
      if (next === "space") kind = null;
      continue;
    }
    if (kind === null && next === "space") continue;
    if (kind !== null && kind !== next) break;
    kind = next;
    last = cell;
  }
  return last;
}

export function copyMotion(read, frame, cursor, key, column) {
  const { total, height } = frame;
  const direction = directionKeys[key];
  const page = pages[key];
  let { row, col } = cursor;
  if (direction === "up" || direction === "down") {
    row += direction === "up" ? -1 : 1;
    col = column;
  } else if (page) {
    const lines = Math.max(1, Math.abs(page) === 1 ? height - 2 : Math.floor(height / 2));
    row += Math.sign(page) * lines;
    col = column;
  } else if (key === "g" || key === "G") {
    row = key === "g" ? 0 : total - 1;
    col = column;
  } else if (key === "{" || key === "}") {
    const step = key === "{" ? -1 : 1;
    while (row + step >= 0 && row + step < total) {
      row += step;
      if (read(row)?.cells.every(({ text }) => blank(text))) {
        return { row, col: 0 };
      }
    }
    return null;
  } else if (["b", "w", "e", "B", "W", "E"].includes(key)) {
    const point = wordMotion(read, total, cursor, key);
    return point && { row: point.row, col: point.col };
  } else {
    const cells = read(row)?.cells ?? [];
    if (direction === "left") return cellAt(cells, col - 1);
    if (direction === "right") return cells.find((cell) => cell.col > col);
    if (key === "^") return cells.find((cell) => !blank(cell.text)) ?? cells[0];
    if (key === "$" || key === "end") return cells.findLast((cell) => cell.text !== "") ?? cells[0];
    if (key === "0" || key === "home") return cells[0];
    return null;
  }
  row = clamp(row, total - 1);
  return cellAt(read(row)?.cells ?? [], col);
}

export class CopySession {
  constructor(target) {
    this.pane = target.pane;
    this.terminal = target.terminal;
    this.mode = "cell";
  }

  frame() {
    const target = focused();
    if (target?.pane !== this.pane || target?.terminal !== this.terminal || target.shown) return null;
    const pane = panes().find(({ pane }) => pane === this.pane);
    const terminal = terminals().find(({ address }) => address === this.terminal);
    const grid = terminalRows(this.terminal, 0, 0);
    if (!pane || !terminal || terminal.state !== "live" || !grid?.total) return null;
    const height = pane.scroll?.len ?? terminal.rows ?? grid.total;
    return {
      total: grid.total,
      offset: pane.scroll?.offset ?? 0,
      fromBottom: pane.scroll?.from_bottom,
      height,
      width: terminal.cols,
      primary: Boolean(pane.scroll),
      selection: target.selection,
    };
  }

  readRows(total) {
    let start = -1;
    let rows = [];
    return (row) => {
      if (row < start || row >= start + rows.length) {
        start = Math.floor(row / 32) * 32;
        const grid = terminalRows(this.terminal, start, 32);
        rows = grid?.total === total ? grid.rows : [];
      }
      const line = rows[row - start];
      return line && { cells: rowCells(row, line.cells), wrapped: line.wrapped };
    };
  }

  async start(sync) {
    const frame = this.frame();
    if (!frame) return false;
    this.entry = frame;
    this.total = frame.total;
    const at = frame.fromBottom ? { row: frame.offset + frame.height - 1, col: 0 } : "cursor";
    this.started = true;
    run("terminal.select", { terminal: this.terminal, at });
    await sync();
    const selected = this.frame()?.selection;
    if (!selected || this.closed) return false;
    this.range = selected;
    const cells = this.readRows(frame.total)(selected.end.row)?.cells ?? [];
    const point = cellAt(cells, selected.end.col) ?? selected.end;
    this.column = point.col;
    this.cursor = { row: point.row, col: point.col };
    return true;
  }

  valid(frame) {
    return frame && frame.primary === this.entry.primary &&
      frame.width === this.entry.width && frame.height === this.entry.height &&
      frame.total >= this.total && sameRange(this.range, frame.selection);
  }

  async apply(key, sync) {
    if (!this.cursor || this.closed) return "exit";
    const frame = this.frame();
    if (!this.valid(frame)) return "invalid";
    this.total = frame.total;
    if (key === "q") return "exit";
    if (key === "/" || key === "?") return "search";
    if (key === "y" || key === "enter") {
      if (this.anchor) {
        run("terminal.copy");
        await sync();
      }
      return "exit";
    }
    if (key === "escape") {
      if (!this.anchor) return "exit";
      this.anchor = null;
      this.mode = "cell";
    } else if (key === "V" || key === "v" || key === "space") {
      this.anchor = this.cursor;
      this.mode = key === "V" ? "line" : "cell";
    } else {
      const read = this.readRows(frame.total);
      const next = copyMotion(read, frame, this.cursor, key, this.column);
      if (!next) return;
      this.cursor = { row: next.row, col: next.col };
      if (!Object.hasOwn(pages, key) && !["j", "k", "up", "down", "g", "G"].includes(key)) {
        this.column = next.col;
      }
    }
    const at = this.anchor ?? this.cursor;
    const { row, col } = this.cursor;
    run("terminal.select", { terminal: this.terminal, at, to: this.cursor, mode: this.mode });
    if (Object.hasOwn(pages, key) && frame.primary) {
      const page = pages[key];
      const lines = Math.sign(page) * Math.max(1, Math.abs(page) === 1 ? frame.height - 2 : Math.floor(frame.height / 2));
      const offset = clamp(frame.offset + lines, frame.total - frame.height);
      const followed = row < frame.offset ? row : Math.max(frame.offset, row - frame.height + 1);
      if (offset !== followed) run("terminal.scroll", { terminal: this.terminal, lines: offset - followed });
    }
    await sync();
    const nextFrame = this.frame();
    if (this.closed || !nextFrame?.selection || nextFrame.primary !== frame.primary ||
        nextFrame.width !== frame.width || nextFrame.height !== frame.height ||
        nextFrame.selection.start.row !== at.row || nextFrame.selection.end.row !== row ||
        (this.mode === "cell" && (nextFrame.selection.start.col !== at.col || nextFrame.selection.end.col !== col))) {
      return "invalid";
    }
    this.range = nextFrame.selection;
    this.total = nextFrame.total;
  }

  close() {
    if (this.closed) return;
    this.closed = true;
    if (!this.started) return;
    const pane = panes().find((pane) => pane.pane === this.pane && pane.terminal === this.terminal);
    const terminal = terminals().find(({ address }) => address === this.terminal);
    if (!pane || terminal?.state !== "live") return;
    // Leave a selection made by the user after the copy view lost focus alone.
    if (!this.range || sameRange(terminal.selection, this.range)) {
      run("terminal.clear_selection", { terminal: this.terminal });
    }
    if (pane.scroll && this.entry.fromBottom !== undefined) {
      const offset = Math.max(0, pane.scroll.total - pane.scroll.len - this.entry.fromBottom);
      if (offset !== pane.scroll.offset) run("terminal.scroll", { terminal: this.terminal, lines: offset - pane.scroll.offset });
    }
  }
}
