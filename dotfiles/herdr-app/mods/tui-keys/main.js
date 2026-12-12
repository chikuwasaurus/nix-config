import { View, div } from "gpui-kit";
import { Input, InputState, ScrollHandle, h_flex, v_flex } from "gpui-base";
import {
  agents, checking, closeOverlay, focused, hc, machines, nextCommand, notify,
  openOverlay, panes, props, run, settings, spaces, terminals, theme, window as appWindow,
} from "herdr";
import {
  copyBindings, copyGuide, copyKeys, directionKeys, gotoBindings, gotoKeys, gotoSearchBindings,
  gotoSearchKeys, guideRows, guideScrollRow, helpBindings, helpKeys, helpSearchBindings, helpSearchKeys,
  keyName, listBindings, listKeys, navigateBindings, navigateGuide, navigateKeys,
  navigatePrefixBindings, prefixBindings, prefixGuide, prefixKey, previewActions,
  resizeBindings, resizeKeys, statusKeys,
} from "./bindings.js";
import { CopySession } from "./copy.js";
import { adjacentGroup, destinations } from "./picker.js";

const mod = "tui-keys";
// Match the command palette's text size. GPUI applies the app's zoom.
const paletteTextSize = 12.8;
const guideRowHeight = 24;
const overlayWidthFraction = 0.9; // Matches overlay.width in mod.json.
const twoColumnWidth = 648;
const singleColumnMaxWidth = 520;
const twoColumnMaxWidth = 800;
const overlayPadding = 8;
const palettePadding = 18;
const idle = () => {};
const prefixGuideBindings = [...prefixGuide(), ...listBindings];
const paneCycleContext = "TuiKeysPaneCycle";
const paneCycleKeys = [...prefixBindings.values()].filter(({ action }) => action === "cycle")
  .map(({ key }) => ({ keystroke: key, action: `${mod}.${key}`, context: paneCycleContext }));
const navigateCommandGuide = prefixGuide([...navigatePrefixBindings.values()])
  .map((binding) => binding.action === "navigate" ? { ...binding, label: "Reset Space preview" } : binding);
const helpSections = [
  ["Prefix", prefixGuideBindings],
  ["Navigate", navigateBindings],
  ["Resize", resizeBindings],
  ["Copy", copyBindings],
  ["Goto", gotoBindings],
  ["Goto search", gotoSearchBindings],
];
const guideScrollBindings = {
  prefix: listKeys,
  help: listKeys,
  navigate: new Map([...listKeys].filter(([key]) => !navigateKeys.has(key))),
  resize: listKeys,
  copy: new Map([...listKeys].filter(([key]) => !copyKeys.has(key))),
  goto: new Map([...listKeys].filter(([key]) => !gotoKeys.has(key))),
};

function liveSpaces() {
  const ready = new Set(machines().filter(({ layout }) => layout === "ready").map(({ name }) => name));
  return spaces().filter(({ machine }) => ready.has(machine));
}

function moveIndex(index, by, count) {
  return (index + by + count) % count;
}

function popupHeader({ program, overlay }, t) {
  return h_flex().px(12).items_center().justify_between().size_full()
    .bg(t.chrome).text_color(t.foreground).text_size(12)
    .child(program)
    .child(div().id("close-program").px(8).py(3).rounded(4).cursor_pointer()
      .hover((el) => el.bg(t.hover))
      .on_click(() => closeOverlay(overlay))
      .child("Close"));
}

export default class TuiKeys extends View {
  init(_props, cx) {
    this.overlay = props()?.overlay;
    this.mode = "prefix";
    if (props()?.program) return;
    this.handle = cx.focus_handle();
    this.scroll = ScrollHandle.new();
    this.guideRowHeights = [];
    if (checking() || !this.overlay) return;

    this.origin = focused();
    this.handle.focus();
    // The shell's Tab focus actions take precedence over raw key events.
    cx.bind_keys(paneCycleKeys);
    cx.spawn(async (cx) => {
      while (!this.closed) {
        const command = await nextCommand();
        if (command === "sync") {
          const resolve = this.acknowledge;
          this.acknowledge = null;
          resolve?.();
        } else {
          this.key(command, cx);
        }
      }
    });
    // Modal focus can be taken by a native dialog, another window, or a command
    // from outside the overlay. Look only while the view owns a mode.
    this.focusWatch = cx.timer.every(150, (cx) => this.watchFocus(cx));
    if (this.origin?.terminal && !this.origin.pane) {
      run("terminal.send_key", { terminal: this.origin.terminal, keys: prefixKey });
      this.dismiss();
    }
  }

  watchFocus(cx) {
    if (this.closed || this.mode === "launching") return;
    const target = focused();
    if (!appWindow()?.active || (!this.editing && !this.handle.is_focused())) {
      this.dismiss();
      return;
    }
    if (this.copy && !this.copyBusy && !this.copy.valid(this.copy.frame())) {
      if (this.mode !== "resize") return this.dismiss();
      this.copy.close();
      this.copy = null;
    }
    if (this.mode === "resize" && target?.pane !== this.resizePane) this.dismiss();
    if (this.mode === "navigate" && (target?.tab !== this.origin?.tab || target?.space !== this.origin?.space)) {
      this.dismiss();
    }
    if (this.mode === "prefix" && this.origin?.pane && target?.pane !== this.origin.pane) this.dismiss();
    if (this.mode === "navigate" && !liveSpaces().some(({ id }) => id === this.candidate)) {
      this.candidate = target?.space;
      cx.notify();
    }
  }

  sync() {
    return new Promise((resolve) => {
      this.acknowledge = resolve;
      run(`${mod}.sync`);
    });
  }

  dispose() {
    if (this.closed) return;
    this.closed = true;
    this.focusWatch?.cancel();
    this.acknowledge?.();
    this.copy?.close();
  }

  dismiss(after = idle) {
    if (this.closed) return;
    this.dispose();
    closeOverlay(this.overlay);
    after();
  }

  async close() {
    this.dispose();
    if (this.launchTarget) await hc(["kill", this.launchTarget]);
    const { program, terminal } = props() ?? {};
    if (program && terminals().some((item) => item.address === terminal && item.state === "live")) {
      run("terminal.kill", { terminal });
    }
  }

  show(mode, cx) {
    this.mode = mode;
    this.editing = false;
    this.copyGuideOpen = false;
    if (this.scroll) this.scroll.scroll_to_item(0);
    cx.notify();
  }

  back(cx) {
    if (this.copy) this.show("copy", cx);
    else this.dismiss();
  }

  scrollGuide(key, cx) {
    const { height: viewport } = this.scroll.viewport_size();
    const { y } = this.scroll.offset();
    const zoom = settings().zoom ?? 1;
    const heights = Array.from({ length: this.guideRowCount }, (_, index) =>
      this.guideRowHeights[index] / zoom || guideRowHeight);
    const row = guideScrollRow(heights, y, viewport, key);
    this.scroll.scroll_to_item(row);
    cx.notify();
  }

  key(key, cx, held = false) {
    if (this.closed || !key || this.mode === "launching") return;
    if (!this.editing && guideScrollBindings[this.mode]?.has(key) && this.guideRowCount) {
      return this.scrollGuide(key, cx);
    }
    if (this.mode === "copy") {
      if (held && key === "escape") return;
      this.copyQueue.push(key);
      if (!this.copyBusy) this.processCopy(cx);
      return;
    }
    if (this.mode === "resize") {
      const action = resizeKeys.get(key)?.action;
      if (action === "exit") return this.back(cx);
      if (action === "move" && focused()?.pane === this.resizePane) {
        run("pane.resize", { pane: this.resizePane, direction: directionKeys[key] });
      }
      return;
    }
    if (this.mode === "navigate") return this.navigate(key, cx);
    if (this.mode === "goto") return this.gotoKey(key, cx);
    if (this.mode === "help") return this.helpKey(key, cx);
    if (held) return;
    const binding = prefixBindings.get(key);
    if (binding) this.dispatch(binding, cx);
    else this.back(cx);
  }

  dispatch(binding, cx) {
    const { command, action, args } = binding;
    const target = focused();
    switch (action) {
      case "cancel": return this.back(cx);
      case "literal":
        if (target?.terminal) run("terminal.send_key", { terminal: target.terminal, keys: prefixKey });
        return this.back(cx);
      case "help":
        this.query = "";
        this.show("help", cx);
        return;
      case "goto":
        this.copy?.close();
        this.copy = null;
        this.query = "";
        this.status = null;
        this.selected = target?.pane;
        this.show("goto", cx);
        return;
      case "navigate":
        this.copy?.close();
        this.copy = null;
        this.origin = target;
        this.candidate = target?.space;
        this.show("navigate", cx);
        return;
      case "resize":
        this.resizePane = target?.pane;
        if (!this.resizePane) return this.dismiss();
        this.show("resize", cx);
        return;
      case "copy":
        if (this.copy) return this.back(cx);
        if (!target?.pane || !target.terminal || target.shown) return this.dismiss();
        this.beginCopy(target, cx);
        return;
      case "cycle": {
        const cycle = panes().filter((pane) => pane.tab === target?.tab);
        if (cycle.some((pane) => pane.zoomed) || cycle.length < 2) return this.dismiss();
        const current = cycle.findIndex((pane) => pane.pane === target.pane);
        if (current < 0) return this.dismiss();
        const next = cycle[moveIndex(current, args.by, cycle.length)];
        return this.dismiss(() => run("pane.focus", { pane: next.pane }));
      }
      case "selectTab": {
        const space = spaces().find(({ id }) => id === target?.space);
        const tab = space?.tabs[args.index - 1];
        return this.dismiss(() => tab && run(command, { id: tab.id }));
      }
      case "selectSpace": {
        const space = liveSpaces()[args.index - 1];
        return this.dismiss(() => space && run(command, { id: space.id }));
      }
      case "moveSpace": {
        const all = spaces();
        const index = all.findIndex(({ id }) => id === target?.space);
        const next = all[index + args.by];
        return this.dismiss(() => {
          if (index >= 0 && next && next.machine === all[index].machine) {
            run("space.move", { id: target.space, index: next.index });
          }
        });
      }
      case "attention": {
        const agent = agents().filter(({ status }) => status === "blocked" || status === "done")
          .reduce((latest, candidate) => (!latest || candidate.seq > latest.seq ? candidate : latest), null);
        return this.dismiss(() => agent && run("agent.focus", { terminal: agent.address }));
      }
      case "worktree":
        return this.dismiss(() => {
          if (target?.space) {
            openOverlay({
              mod: "worktree", kind: "dialog", width: 440, height: 260,
              props: { space: target.space, folder: target.cwd, action: "new" },
            });
          }
        });
      case "popup":
        return this.launch(args.program, target, cx);
      default:
        return this.dismiss(() => run(command, args));
    }
  }

  navigationContext() {
    const entries = liveSpaces();
    const index = entries.findIndex(({ id }) => id === this.candidate);
    const activeId = focused()?.space;
    const activeMachine = entries.find(({ id }) => id === activeId)?.machine;
    return { entries, index, activeMachine, canRunActions: index < 0 || entries[index].machine === activeMachine };
  }

  navigate(key, cx) {
    const action = navigateKeys.get(key)?.action;
    if (action === "cancel") return this.dismiss();
    const { entries, index, activeMachine, canRunActions } = this.navigationContext();
    if (!canRunActions && !previewActions.has(action)) return;
    if (action === "previewPrevious" || action === "previewNext") {
      if (entries.length) {
        const forward = action === "previewNext";
        const next = index < 0 ? (forward ? 0 : entries.length - 1) : moveIndex(index, forward ? 1 : -1, entries.length);
        this.candidate = entries[next].id;
        this.scroll.scroll_to_item(navigateGuide(entries[next].machine === activeMachine).length + next);
        cx.notify();
      }
      return;
    }
    if (action === "confirm") {
      return this.dismiss(() => index >= 0 && run("space.select", { id: entries[index].id }));
    }
    if (action === "select") {
      const space = entries[Number(key) - 1];
      if (space) this.dismiss(() => run("space.select", { id: space.id }));
      return;
    }
    if (action === "left" || action === "right") return run("pane.go", { direction: action });
    if (action === "cycle") return this.dispatch(prefixBindings.get(key), cx);
    const binding = navigatePrefixBindings.get(key);
    if (binding) this.dispatch(binding, cx);
  }

  beginCopy(target, cx) {
    const copy = new CopySession(target);
    this.copy = copy;
    this.copyQueue = [];
    this.show("copy", cx);
    this.processCopy(cx, true);
  }

  processCopy(cx, starting = false) {
    this.copyBusy = true;
    cx.spawn(async (cx) => {
      try {
        if (starting && !await this.copy.start(() => this.sync())) return this.dismiss();
        await this.drainCopy(cx);
      } catch (error) {
        console.log(`tui-keys: ${error}`);
        this.dismiss();
      } finally {
        this.copyBusy = false;
      }
    });
  }

  async drainCopy(cx) {
    while (!this.closed && this.copy && this.copyQueue.length) {
      const key = this.copyQueue.shift();
      if (this.mode !== "copy") {
        this.key(key, cx);
        continue;
      }
      const action = copyKeys.get(key)?.action;
      if (action === "prefix") {
        this.show("prefix", cx);
        continue;
      }
      if (action === "guide" || (action === "escape" && this.copyGuideOpen)) {
        if (!this.copyGuideOpen) this.scroll.scroll_to_item(0);
        this.copyGuideOpen = action === "guide";
        cx.notify();
        continue;
      }
      const result = await this.copy.apply(key, () => this.sync());
      if (this.closed) return;
      if (result === "search") return this.dismiss(() => run("terminal.search"));
      if (result) return this.dismiss();
      cx.notify();
    }
  }

  launch(program, target, cx) {
    const context = spaces().find(({ id }) => id === target?.space);
    const name = `tui-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
    this.launchTarget = context?.machine ? `${context.machine}/${name}` : name;
    this.copy?.close();
    this.copy = null;
    this.show("launching", cx);
    cx.spawn(async () => {
      try {
        const result = await hc([
          "run", "--bg", "--json", "--no-parent", "--rm", "--name", name,
          ...(context?.machine ? ["--on", context.machine] : []),
          ...(target?.cwd ? ["--cwd", target.cwd] : []),
          "--", program,
        ]);
        const output = JSON.parse(result.stdout || "{}");
        if (result.code !== 0 || !output.address) {
          throw new Error(output.error?.message || result.stderr || "No terminal was started");
        }
        const terminal = output.address;
        if (this.closed) {
          await hc(["kill", terminal]);
          return;
        }
        this.launchTarget = null;
        this.dismiss(() => openOverlay({
          kind: "dialog", modal: true, width: 0.9, height: 0.9,
          layout: {
            type: "column",
            children: [
              { type: "block", size: { px: 30 }, content: { mod, props: { terminal, program } } },
              { type: "block", content: { terminal } },
            ],
          },
        }));
      } catch (error) {
        this.dismiss(() => notify({ title: `Could not open ${program}`, body: String(error), level: "error" }));
      }
    });
  }

  startSearch(cx) {
    const picker = this.mode === "goto";
    this.editing = true;
    if (picker) this.status = null;
    this.input = InputState.new({ placeholder: "Type to filter…", value: this.query });
    this.input.on("change", (_event, cx) => {
      this.query = this.input.value();
      this.selected = undefined;
      this.scroll.scroll_to_item(0);
      cx.notify();
    });
    this.input.on("blur", () => {
      if (this.editing) this.dismiss();
    });
    if (picker) this.input.on("submit", () => this.acceptDestination());
    this.input.focus();
    cx.notify();
  }

  stopSearch(cx) {
    this.editing = false;
    this.handle.focus();
    this.input.release();
    this.input = null;
    cx.notify();
  }

  helpKey(key, cx) {
    const action = (this.editing ? helpSearchKeys : helpKeys).get(key)?.action;
    if (action === "stopSearch") return this.stopSearch(cx);
    if (action === "close") return this.back(cx);
    if (action === "search") return this.startSearch(cx);
    if (action === "clear") {
      this.query = "";
      this.input.set_value("");
      this.scroll.scroll_to_item(0);
      cx.notify();
    }
  }

  gotoRows() {
    return destinations(liveSpaces(), panes(), agents(), terminals(), this.query, this.status);
  }

  acceptDestination() {
    const rows = this.gotoRows();
    const target = rows.find(({ id }) => id === this.selected) ?? (!this.selected ? rows[0] : null);
    if (target) this.dismiss(() => run(...target.action));
  }

  gotoKey(key, cx) {
    const action = (this.editing ? gotoSearchKeys : gotoKeys).get(key)?.action;
    if (!action) return;
    if (action === "stopSearch") return this.stopSearch(cx);
    if (action === "close") return this.dismiss();
    if (action === "search") return this.startSearch(cx);
    if (action === "accept") return this.acceptDestination();
    if (action === "filter") {
      this.status = statusKeys[key] ?? null;
      if (key !== "backspace") this.query = "";
      this.selected = undefined;
      this.scroll.scroll_to_item(0);
      cx.notify();
      return;
    }
    const rows = this.gotoRows();
    if (!rows.length) return;
    const current = Math.max(0, rows.findIndex(({ id }) => id === this.selected));
    const delta = { previous: -1, next: 1 }[action];
    let next = current;
    if (delta) next = Math.min(rows.length - 1, Math.max(0, current + delta));
    else if (action === "group") next = adjacentGroup(rows, current, key === "right");
    else if (action === "first") next = 0;
    else if (action === "last") next = rows.length - 1;
    this.selected = rows[next].id;
    this.scroll.scroll_to_item(next);
    cx.notify();
  }

  guide(rows, t, columns = 1) {
    const keyWidth = this.mode === "prefix" ? 88 : 140;
    const entry = ({ key, label }) =>
      h_flex().gap(10).items_center().min_h(guideRowHeight).min_w(0)
        .child(div().w(keyWidth).max_w_2_5().flex_none().text_color(t.accent).child(key))
        .child(div().flex_1().min_w(0).child(label));
    if (columns === 1) return rows.map((row) => entry(row).flex_none());

    const split = Math.ceil(rows.length / 2);
    return rows.slice(0, split).map((row, index) => {
      const next = rows[index + split];
      return h_flex().gap(18).flex_none()
        .child(entry(row).flex_1())
        .child(next ? entry(next).flex_1() : div().flex_1());
    });
  }

  guideSection(title, rows, t, columns = 1) {
    return [
      div().min_h(guideRowHeight).flex_none().font_semibold().text_color(t.muted).child(title),
      ...this.guide(rows, t, columns),
    ];
  }

  renderGoto(t) {
    const rows = this.gotoRows();
    const selected = rows.find(({ id }) => id === this.selected) ?? rows[0];
    const list = rows.map((row, index) =>
      h_flex().id(row.id).px(6).min_h(guideRowHeight).flex_none().gap(10).items_center().cursor_pointer()
        .when(selected?.id === row.id, (el) => el.bg(t.selected))
        .hover((el) => el.bg(t.hover))
        .on_click(() => {
          this.selected = row.id;
          this.acceptDestination();
        })
        .child(div().w(138).flex_none().truncate().text_color(t.muted)
          .child(index === 0 || rows[index - 1].space !== row.space ? row.group : ""))
        .child(div().w(70).flex_none().truncate().text_color(t.muted).child(row.tab))
        .child(div().flex_1().min_w(0).truncate().child(row.label))
        .child(div().text_color(t[row.status] ?? t.dim).child(row.status ?? "")));
    return {
      rows: list,
      hint: selected?.detail || (rows.length ? "" : "No matching panes"),
    };
  }

  render() {
    const t = theme();
    if (props()?.program) return popupHeader(props(), t);
    const isPrefix = this.mode === "prefix";
    const hasPalette = this.mode !== "copy" || this.copyGuideOpen;
    const isKeyList = isPrefix || this.mode === "help";
    const zoom = settings().zoom ?? 1;
    const overlayWidth = this.overlayWidth ??
      (this.overlay ? window.viewport_size().width * overlayWidthFraction : 0);
    const availableWidth = overlayWidth / zoom - 2 * overlayPadding;
    const columns = (isKeyList || this.mode === "copy") && availableWidth >= twoColumnWidth ? 2 : 1;
    const maxWidth = columns === 2 ? twoColumnMaxWidth : singleColumnMaxWidth;
    const listHeight = this.mode === "copy" ? 192 : 308;
    let rows;
    let title;
    let hint;
    switch (this.mode) {
      case "navigate": {
        title = "Navigate";
        const { entries, canRunActions } = this.navigationContext();
        rows = this.guide(guideRows(navigateGuide(canRunActions)), t).concat(entries.map((space, index) =>
          div().id(space.id).px(6).min_h(guideRowHeight).flex_none()
            .when(space.id === this.candidate, (el) => el.bg(t.selected))
            .text_color(space.id === this.candidate ? t.accent : t.foreground)
            .child(`${canRunActions && index < 9 ? `${index + 1}  ` : ""}${space.machine ? `${space.machine} / ` : ""}${space.name}`)));
        if (canRunActions) {
          rows.push(...this.guideSection("Additional commands while navigating", guideRows(navigateCommandGuide), t));
        }
        break;
      }
      case "resize":
        title = "Resize pane";
        rows = this.guide(guideRows(resizeBindings), t);
        break;
      case "copy":
        title = "Copy";
        if (this.copy?.anchor) {
          title += this.copy.mode === "line" ? " · Line" : " · Character";
          if (hasPalette) title += " selection";
        }
        rows = hasPalette ? this.guide(guideRows(copyGuide(Boolean(this.copy?.anchor))), t, columns) : [];
        break;
      case "goto": {
        title = "Go to pane or agent";
        const picker = this.renderGoto(t);
        rows = [...picker.rows, ...this.guideSection("Goto keys",
          guideRows(this.editing ? gotoSearchBindings : gotoBindings), t)];
        hint = picker.hint;
        break;
      }
      case "launching":
        title = "Starting terminal…";
        rows = [];
        break;
      case "help": {
        title = "TUI keybinding help";
        const query = (this.query ?? "").trim().toLowerCase();
        const helpControls = this.editing ? helpSearchBindings : helpBindings;
        rows = this.guide(guideRows(this.copy ? helpControls.map((binding) =>
          binding.action === "close" ? { ...binding, label: "Return to Copy" } : binding) : helpControls), t, columns);
        for (const [section, entries] of helpSections) {
          const matches = guideRows(entries).filter(({ key, label, search }) =>
            `${section} ${key} ${label} ${search}`.toLowerCase().includes(query));
          if (matches.length) rows.push(...this.guideSection(section, matches, t, columns));
        }
        break;
      }
      default:
        title = "Ctrl+' · Prefix";
        rows = this.guide(guideRows(prefixGuideBindings), t, columns);
    }
    if (hasPalette && !isKeyList && !this.editing && guideScrollBindings[this.mode]) {
      const scrollBindings = new Set(guideScrollBindings[this.mode].values());
      rows.push(...this.guide(guideRows([...scrollBindings]), t, columns));
    }
    this.guideRowCount = rows.length;
    const palette = v_flex().id(mod).track_focus(this.handle).min_h(0)
      .bg(t.popover).border_1().border_color(t.border).rounded(8).shadow_lg().overflow_hidden()
      .text_color(t.foreground)
      .when(!hasPalette, (el) => el.px(8).py(3).text_size(11))
      .when(hasPalette, (el) => el.w_full().max_w(maxWidth).gap(10).py(palettePadding)
        .text_size(paletteTextSize))
      .on_mouse_down_out(({ button }, cx) => {
        if (button !== "left" && button !== "right") return;
        cx.stop_propagation();
        this.dismiss();
      })
      .when(isPrefix || this.mode === "navigate", (el) => {
        el.key_context(paneCycleContext);
        for (const { keystroke, action } of paneCycleKeys) {
          el.on_action(action, (_event, cx) => {
            cx.stop_propagation();
            this.key(keystroke, cx);
          });
        }
        return el;
      })
      .on_key_down((event, cx) => {
        const key = keyName(event);
        if (!key) return;
        if (this.editing && (key === "enter" ||
            !(this.mode === "help" ? helpSearchKeys : gotoSearchKeys).has(key))) return;
        cx.stop_propagation();
        this.key(key, cx, event.is_held);
      })
      .when(hasPalette, (el) => el.child(div().mx(palettePadding).flex_none().font_semibold().child(title)))
      .when(!hasPalette, (el) => el.child(h_flex().items_center().gap(8)
        .child(div().font_semibold().child(title))
        .child(div().text_color(t.muted).child("? Help"))))
      .when(this.editing, (el) => el.child(Input.new(this.input)
        .h(34).mx(palettePadding).flex_none().px(6).rounded(4).bg(t.background).text_size(paletteTextSize)))
      // Pad the rows inside the viewport so the scrollbar stays at the panel edge.
      .when(rows.length > 0, (el) => el.child(v_flex().min_h(0)
        .when(!isKeyList, (el) => el.max_h(listHeight))
        .child(v_flex().id("tui-key-rows").h_auto().min_h(0).px(palettePadding)
          .overflow_y_scrollbar().mode("always").track_scroll(this.scroll)
          .children(rows.map((row, index) => v_flex().id(`guide-row-${index}`).flex_none().min_w(0)
            .on_size_change(({ height }) => { this.guideRowHeights[index] = height; })
            .child(row))))))
      .when(Boolean(hint), (el) => el.child(div().mx(palettePadding).min_h(18).flex_none()
        .truncate().text_color(t.muted).child(hint)));

    return v_flex().id("tui-keys-overlay").w_full().min_h(0).p(overlayPadding)
      .when(hasPalette, (el) => el.items_center())
      .when(!hasPalette, (el) => el.items_end())
      .on_size_change(({ width }, cx) => {
        if (width === this.overlayWidth) return;
        this.overlayWidth = width;
        cx.notify();
      })
      .child(palette);
  }
}
