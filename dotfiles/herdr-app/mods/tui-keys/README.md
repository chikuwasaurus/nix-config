# TUI keys for Herdr App

This mod brings Herdr TUI's keyboard controls to the standard Herdr App
interface. The compatibility baseline is Herdr App 0.1.20, Herdr Core 0.1.23,
and Herdr TUI 0.9.5. Home Manager links the App configuration directory, which
contains the mod and its bindings. [keys.json](../../keys.json)

Press `Ctrl+'` to open Which-key, then press a command key. Press `Esc` to
cancel. Pressing `Ctrl+'` twice sends the literal chord to the terminal.
`Ctrl+b` goes directly to the terminal.
In Which-key, Help, Navigate, and Resize, use `PageUp` / `PageDown` to scroll
by about a page, `Ctrl+U` / `Ctrl+D` by about half a page, and `Home` / `End`
to jump to either end. In Which-key, Help, and Resize, `Ctrl+P` / `Ctrl+N`
scrolls by about a row.
In Copy's key guide, `Ctrl+P` / `Ctrl+N` scrolls the list. In Goto,
`PageUp` / `PageDown` and `Ctrl+U` / `Ctrl+D` scroll the list by about a page
and half a page respectively. `Ctrl+P` / `Ctrl+N` moves the selection.
Help groups searchable bindings by mode. Navigate lists additional commands
below its Space candidates, and Goto lists its keys below the results.

## Keybindings

The keys below follow the prefix unless marked as direct. A TUI workspace
corresponds to an App Space.

| Operation | Keys | Herdr App behavior |
| --- | --- | --- |
| Create, rename, or close a workspace | `Shift+n/w/d` | Uses the standard Space commands and confirmation dialog. |
| Switch workspaces | `.` / `,`, or `w` then `1–9` | Steps to the next or previous Space, or selects it by number in the App's machine-grouped order. |
| Reorder workspaces | `Ctrl+j/k` | App extension. Moves the current Space within its machine's group. |
| Create, switch, rename, or close tabs | `c`, `n/p`, `1–9`, `Shift+t/x` | Uses standard Tab commands. Next and previous follow the App's settled-tab behavior. |
| Reorder tabs | `Alt+p/n` | Uses `tab.move`. |
| Split, focus, swap, or cycle panes | `v`, `-`, `h/j/k/l`, `Shift+h/j/k/l`, `Tab` / `Shift+Tab` | Splits right or down and uses the App's directional focus rules. |
| Rename, close, or zoom a pane | `Shift+p`, `x`, `z` | Uses standard Pane commands. |
| Navigate Spaces and panes | `w` | `Ctrl+P` / `Ctrl+N` or `k/j` previews the previous or next Space, `Enter` confirms it, and `1–9` selects it directly. `h/l` and the left/right arrows move pane focus immediately. `Tab` / `Shift+Tab` cycles panes and exits. `Esc`, `Ctrl+[`, or `Ctrl+'` discards the preview. |
| Resize panes | `r` | Hold or repeat `h/j/k/l` or the arrow keys. Exit with `r`, `Enter`, or `Esc`. The App moves the divider by 40 px per step. The TUI uses 5% of the split ratio. |
| Copy from scrollback | `[` | Supports cell, word, paragraph, line-end, and page motions, plus character and line selection. |
| Find terminal text | `/` in Copy | Opens the standard Find bar. `Enter` and `Shift+Enter` move between matches. |
| Go to a pane or agent | `g` | Lists panes by Space and filters by search text or agent status. The standard App picker remains available through its direct shortcut and lists tabs. |
| Navigate agents | Direct `Alt+Up/Down`, or prefix then `o` | The direct bindings use standard agent navigation. `o` jumps to the latest agent marked `blocked` or `done`. |
| Show Help, open Settings, or toggle the sidebar | `?`, `s`, `b` | Help uses the mod's keybinding definitions. Settings and the sidebar use standard App commands. |
| Detach or reload configuration | `q`, TUI `Shift+r` | `q` closes the window and leaves terminals running. The App reloads configuration files automatically. |
| Create a worktree | `Shift+g` | Opens the standard New Worktree dialog. Open and Remove are available in the App menus. |
| Open a temporary terminal | `Alt+g/y/s` | Runs lazygit, yazi, or scooter on the current machine in the active pane's working directory. |
| Review Git changes in hunk | `Alt+d` | Opens `hunk diff` in a popup terminal in the active pane's working directory. |
| Open scrollback in an editor | `e` | Unavailable through the current App API. |

The App also accepts `Alt+j/k` and `Alt+1–9` after the prefix when those
shortcuts reach it. On macOS, OmniWM uses the corresponding Option chords
for window focus and workspace selection.

Indexed agent selection, last-pane focus, direct directional resize, pane
clearing, and arbitrary plugin actions are unbound in the current TUI
configuration. The existing App binding for `terminal.paste_image` covers image
pasting.

## Copy mode and compatibility limits

Copy opens with the key guide hidden. The upper-right badge shows the current
selection mode and the `? Help` shortcut. Press `?` to show the guide and
`Esc` to hide it while keeping the current selection and staying in Copy.

Use `h/j/k/l` or the arrow keys to move, `v` or `Space` to select characters, and
`V` to select lines. Press `y` or `Enter` to copy the selection and exit.
With the guide hidden, `Esc` clears an active selection and exits when there is
no selection.
`q` exits directly.

Copy uses Ghostty cell data from `terminalRows()` and the App's native
`terminal.select` command. It displays the cursor as a single-cell selection.
If history pruning, reflow, or a screen switch invalidates the selected range,
Copy exits. The current API lacks a dedicated copy cursor and a way to
guarantee that the viewport stays pinned during output. On Linux, selections
follow the App's usual primary-selection behavior.
[Issue #360](https://github.com/herdrdev/herdr-app/issues/360) ·
[Issue #1287](https://github.com/herdrdev/herdr-app/issues/1287)

Find runs in the standard terminal search bar. TUI-style `n/N` and direct copying
of search matches are unavailable in Copy mode. The App's agent jump also leaves
notifications in place.

## Verification

From the repository root, run:

```sh
herdr-app check dotfiles/herdr-app/mods/tui-keys
node --test dotfiles/herdr-app/mods/tui-keys/tests/keyboard.test.mjs
```

Use a separate `HERDR_APP_HOME` and an isolated Core when testing shortcuts,
clipboard behavior, and focus in the GUI. The NixOS GUI checks covered mode
transitions, repeated resizing, popup cleanup, and copying Japanese, fullwidth
characters, combining characters, and ZWJ emoji while terminal output continued.
The Home Manager configuration evaluated for all three hosts. macOS GUI
behavior and IME composition remain unverified.

## References

The official Tmux prefix mod served as a reference for the overlay. The
community mods informed the behavior and are listed as MIT-licensed. This mod
is an independent implementation.
[Tmux prefix](https://herdr.dev/mods/herdrdev/tmux-prefix/) ·
[herdr-tui-mode](https://github.com/kryptamine/herdr-tui-mode) ·
[herdr-modes](https://github.com/BalajiLeninrajan/herdr-modes) ·
[herdr-copy-mode](https://github.com/willfish/herdr-copy-mode)
