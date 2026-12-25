# Keymap guide

The leader key is `<Space>`. Every leader mapping is at most two keypresses after the leader:
one group key and one action key. No leader mapping is a prefix of another leader mapping, so no leader key waits for a timeout.

Press `<leader>?` to see buffer-local keymaps, or `<leader>fk` to search every keymap.

## Quick reference

| Keys | Action |
|---|---|
| `<leader>w` / `<leader>q` | Save / quit all |
| `<leader><leader>` | Find files (most recently used first) |
| `<leader>e` | Open or focus file tree |
| `<leader>t` | Toggle terminal |
| `<C-h/j/k/l>` | Move between windows (`<C-k>` from a bottom panel returns to the last code window, not the file tree) |
| `<S-h>` / `<S-l>` | Previous / next buffer |
| `s` | Flash jump |

## Groups

### Find (`f`)
| Keys | Action |
|---|---|
| `<leader><leader>` | Files (frecency) |
| `fw` | Live grep (recently used files first) |
| `fb` | Buffers |
| `fo` | Recent files |
| `fc` | Grep word under cursor |
| `fh` | Help tags |
| `fk` | Keymaps |
| `ft` | Colorscheme |
| `fn` | Notification history |

To search only some folders of a project, put a whitelist `.ignore` file at its root (ripgrep reads it with higher priority than `.gitignore`, so `<leader><leader>`, `fw` and `fc` follow it; so does any other `rg` run in that folder):

```
/*
!/lib/
!/docs/
!/.docs/
!/.docs/**
```

`/*` hides everything at the root and each `!/folder/` brings one back. Add `!/folder/**` as well when `.gitignore` only excludes a subfolder of it (like `.docs/learn/`).
| `fn` | Notification history |

### Buffer (`b`)
| Keys | Action |
|---|---|
| `bd` | Close buffer |
| `bo` | Close other buffers |
| `bs` | Pick buffer |

### Diagnostics (`d`)
| Keys | Action |
|---|---|
| `dd` | Workspace diagnostics (Trouble) |
| `db` | Buffer diagnostics (Trouble) |
| `dt` | Toggle diagnostic virtual text |
| `dh` | Toggle LSP inlay hints (off by default) |

### Git (`g`)
| Keys | Action |
|---|---|
| `gg` | Neogit |
| `gc` / `gs` | Commits / status (Telescope) |
| `ga` / `gr` | Stage / reset hunk |
| `gn` / `gp` | Next / previous hunk; wraps around at the last / first hunk of the file (uses `]c` / `[c` in diffview buffers of a commit) |
| `gd` | Diff current file |
| `gb` | Blame current line in a float (works on both diffview sides) |
| `gv` | Diffview of the working tree (reuses the open one; never reuses a commit view) |
| `gx` | Resolve merge conflicts (Diffview 3-way, only when conflicts exist) |
| `gf` | File history |
| `gq` | Close every open diffview, from any tab |
| `gz` | Toggle full-file view in diff |
| `gw` / `gW` | Switch or delete / create worktree |

### Claude Code (`a`)
| Keys | Action |
|---|---|
| `ac` | Toggle Claude |
| `af` | Focus Claude |
| `am` | Select model |
| `ab` | Add current buffer |
| `as` | Send selection (visual) / add file (file tree) |
| `aa` / `ad` | Accept / deny diff |
| `at` | Toggle NeoCodeium |

### Codex (`o`)
| Keys | Action |
|---|---|
| `oc` | Toggle chat |
| `ob` | Add current file |
| `os` | Add selection (visual) |
| `od` | Add diagnostic |
| `op` | Compose context |
| `or` | Open pending request |
| `oi` | Interrupt turn |
| `oq` | Stop app-server |

### Flutter (`r`)
| Keys | Action |
|---|---|
| `rr` / `rq` | Run / quit app |
| `rt` / `rh` | Hot restart / hot reload |
| `rd` / `re` | Devices / emulators |
| `ro` | Toggle outline |
| `rl` / `rz` | Toggle / clear log |
| `ri` | Toggle inspect widget |
| `rw` | Open DevTools |
| `rg` | Toggle the widget tree of the running app, listing only widgets created by project code (framework, Flutter SDK and package widgets are hidden; their project children attach to the nearest project ancestor). In the tree: `<CR>` jump to the widget source (focus moves to the code window) and highlight it on the device, `<Tab>` fold, `i` inspect, `z` / `Z` zoom into / out of a subtree, `s` switch UI isolate (when the app has several), `r` refresh, `q` close. Deep branches slide left with the cursor so the current widget always fits; the `‹N›` column shows the real depth. Moving the tree cursor only highlights that widget on the device (no code navigation); picking a widget on the device selects it in the tree and shows its source |
| `rp` | `pub get` |
| `rm` | Rename symbol |
| `ra` / `rx` | Reanalyze (keeps the server) / restart dartls (each shows a notice when triggered) |
| `rs` | Flutter commands (Telescope) |

### Go (`j`, Go buffers only)
Every command below runs from the module root of the current file (wherever nvim was opened), saves modified Go files first, and streams its output into one panel at the bottom while the cursor stays in the code (`lua/config/go/`). Starting a command stops the previous one. In the panel (`<C-j>` to enter, `<C-k>` to leave, `q` to close), `<CR>` on a `file.go:line` opens that location, and `i` types into the running program.

| Keys | Action |
|---|---|
| `jt` | Run the test, table case, benchmark or fuzz seeds under the cursor |
| `jf` / `jp` / `jy` | Run the tests of the file / package / whole module |
| `jl` | Run the last test again |
| `jk` | Debug the test under the cursor (set a breakpoint with `kb` first) |
| `jq` | Stop the running test or Go command |
| `jw` | Toggle re-running the file's tests on save |
| `jn` | Jump to the next failed test of the project (wraps around) |
| `jo` | Output of the test under the cursor only |
| `jz` | Toggle the output panel (also from inside it) |
| `jv` | Toggle the test tree (`?` inside it lists its keys) |
| `ja` | Switch between code and test file |
| `jb` | Build the whole module without keeping a binary |
| `jr` | Run the program |
| `jd` | Debug the program (set a breakpoint with `kb` first) |
| `jc` | Measure coverage of the module and mark covered / uncovered lines |
| `ju` | Generate a test skeleton for the function |
| `je` | Insert `if err != nil` |
| `js` | Fill the fields of the struct literal on the line |
| `jg` | Add `json` tags to the struct |
| `ji` | Implement an interface: type its name, e.g. `io.Reader` |
| `jj` | Convert the selected JSON to a struct (visual mode; a linewise selection is replaced) |
| `jm` | `go mod tidy` |
| `jx` | Search every Go command |

### Go tools (`v`, Go buffers only)
| Keys | Action |
|---|---|
| `va` / `vx` | Generate tests for every / every exported function in the file |
| `vb` | Open documentation in the browser |
| `vc` | Start a doc comment |
| `vd` | `go mod download` |
| `ve` | Generate enum helpers (type needs an `ENUM(...)` comment) |
| `vf` / `vg` / `vv` | `go fix` (package) / `go generate` (file) / `go vet` (module) |
| `vh` | Hide coverage marks |
| `vl` | Lint with golangci-lint |
| `vm` | Generate mocks of the file's interfaces in `mocks/` |
| `vo` | Toggle the package outline |
| `vr` | Generate variables for the return values of a call |
| `vs` | Add the missing cases of a switch |
| `vt` | Remove all struct tags |
| `vu` | Vulnerability check |

`gopls` is started by go.nvim and uses the LSP keymaps above: `gd` definition, `gi` implementation, `K` signature and docs, `grr` usages, `grn` rename across files, `gra` code actions (Extract variable, Extract function, Inline call). Saving a Go file runs `goimports` (format plus imports).

Saving a Dart file never blocks: the file is written immediately, then dartls formats the buffer and runs `source.fixAll` (Fix All) in the background and writes again if anything changed (`lua/config/flutter/save.lua`). Leaving insert mode does not save. Bloc code actions (`gra` on a widget: Wrap with BlocBuilder/Listener/Provider/Selector/Consumer) come from none-ls, which `flutter_bloc.lua` sets up.

### Java (`l`, Java buffers only)
| Keys | Action |
|---|---|
| `lr` | Run the application (asks which main class if there are several) |
| `ls` | Stop the application |
| `ll` | Toggle the run log window |
| `lt` | Run the test under the cursor |
| `lc` | Run the tests of the current class |
| `ld` | Debug the test under the cursor |
| `lb` | Build the workspace |
| `lp` | Open the run profiles UI |

`jdtls` is started by nvim-java together with the Spring Boot tools, and uses the LSP keymaps above. On the first Java file, mason downloads JDK 17, jdtls, java-test, java-debug-adapter and the Spring Boot tools, which can take a few minutes.

### Rust (`u`, Rust and `Cargo.toml` buffers only)
| Keys | Action |
|---|---|
| `ur` / `ut` | Pick and run a target / a test |
| `ud` | Pick a target to debug (needs `codelldb`, installed by Mason) |
| `ua` | Code actions, grouped as rust-analyzer sends them |
| `uh` | Hover with actions (run, debug, go to) |
| `ue` | Expand the macro under the cursor recursively |
| `ux` | Explain the next diagnostic that has an error code (rustc error index) |
| `ug` | Show the next diagnostic fully rendered, as `cargo build` prints it |
| `uc` / `uo` / `up` | Open `Cargo.toml` / docs.rs for the symbol / the parent module |
| `uv` / `uf` | `Cargo.toml`: versions popup / features popup of the crate under the cursor |
| `uu` / `un` | `Cargo.toml`: update every crate to the newest compatible version / upgrade every crate to the newest version |

`rust-analyzer` is started by rustaceanvim (not by Mason or nvim-lspconfig) and uses the LSP keymaps above; install it with `rustup component add rust-analyzer`. In `Cargo.toml`, crates.nvim runs an in-process language server: completion of crate versions and features, `K` crate info, and `gra` code actions to update or upgrade a single crate. Every `.toml` file (including `Cargo.toml` and `rust-analyzer.toml`) also gets taplo from Mason: syntax errors as diagnostics and formatting with `grf`. Debug targets are loaded into nvim-dap when rust-analyzer attaches, so `kc` also starts a Rust debug session.

### Just (`s`)
| Keys | Action |
|---|---|
| `ss` | Pick a recipe of the `justfile` in the current directory and run it |
| `sr` | Run the `default` recipe (errors if the `justfile` has none) |
| `sq` | Stop the running recipe |
| `sc` | Create a template `justfile` (asks before overwriting) |
| `sl` | Toggle the output (quickfix) window |

A recipe with parameters asks for each value; a parameter with a default shows it in brackets with an empty field (`mode [build]:`), so `<CR>` keeps the default and typing replaces it without deleting anything, while `<Esc>` cancels. A parameter without a default, such as a variadic `*ARGS`, needs a non-empty value. Output goes to the quickfix list, which opens at the bottom when any recipe starts, takes the cursor and follows the output; closing it (`q` or `sl`) returns the cursor to the code window, never to the file tree. A notification marks each step: running, finished (with the time taken), failed (with the exit code) or stopped. Only one recipe runs at a time.

### Android (`p`)
| Keys | Action |
|---|---|
| `pm` | Open the Android menu (targets, tools, actions) |
| `pb` | Build, install, launch and open logcat |
| `pr` | Run the app on the selected target |
| `ps` | Stop the running app |
| `pl` | Open the logcat dock |
| `pg` | Browse and run Gradle tasks |

Provided by `android-nvim-plugin`; its default `<leader>a*` mappings are disabled because `a` belongs to Claude Code. It finds the Gradle root by walking up from the current file; for React Native projects it also uses the `android/` folder (with `settings.gradle`) found in any parent directory, so the keys work from `src/` files too. It needs the Android SDK tools and `adb`.

### Debug (`k`)
| Keys | Action |
|---|---|
| `kb` / `kd` | Toggle breakpoint / conditional breakpoint |
| `kp` | Logpoint: print a message to the REPL (`{expression}` is evaluated) without stopping the app; `Tab` completes names found in the file (type a few letters, e.g. `to` → `{total}`) |
| `kl` / `kx` | List all breakpoints in the quickfix window / clear all breakpoints |
| `kc` | Start or continue debugging |
| `kn` / `ki` / `ko` | Step over / into / out |
| `ku` | Toggle the debug UI (scopes, stacks, breakpoints, watches, console) |
| `kr` | Toggle the debug REPL |

Stepping stays inside project code: Flutter SDK and external package libraries are not stepped into (`debugSdkLibraries` / `debugExternalPackageLibraries` are off in the launch configuration). The REPL window follows new output automatically (logpoint messages, `print`) unless you are inside it. A logpoint fires before its line runs, so it can only print variables assigned on earlier lines. While the debugger is stopped the app is frozen, so the status line shows a "paused" indicator until you continue with `kc`. When a session stops at a breakpoint, a notification names the file and line (press `kc` to continue) and nvim jumps to the tab showing that source, so a stopped app is never hidden behind the Flutter log tab. On Android, starting a Flutter session first marks the app as "being debugged" (`adb shell am set-debug-app --persistent <applicationId>`, undo with `adb shell am clear-debug-app`), so Android does not show the "isn't responding" dialog or kill the app while it is paused at a breakpoint. Breakpoints can be set or cleared while the app is running; they take effect the next time that line executes. The UI opens only when a session stops at a breakpoint (a plain `FlutterRun` through DAP does not open it) and closes when the session ends. Go uses `<leader>jd` / `<leader>jk` (`dlv`, `lua/config/go/debug.lua`); Dart/Flutter uses the launch configuration from flutter-tools.

### Notebook (`h`, notebook buffers only)

| Keys | Action |
|---|---|
| `hr` | Run the current cell |
| `ha` | Run all cells |
| `hk` | Pick Jupyter kernel |
| `hi` | Interrupt the running cell |
| `hx` | Restart the kernel |
| `hm` | Convert the cell to Markdown |
| `hc` | Convert the cell to code |
| `hu` | Move the cell up |
| `hd` | Move the cell down |

Open with `:edit notebook.ipynb`. Saved outputs appear on reopening; `:w` saves cells and outputs.
`i` or `<Enter>` edits a cell; `<Esc>` returns to cell navigation. All optional plugin keymaps are disabled
except the nine mappings above (Normal mode only). Use `:JupynvimClearOutputs` to clear saved outputs.
Existing window and multicursor mappings remain available.

Install a kernel in the project's environment (`uv pip install ipykernel`); jupynvim detects project `.venv` environments.
For a shared fallback kernel, run `uv venv ~/.local/share/jupynvim/venv`,
`uv pip install --python ~/.local/share/jupynvim/venv/bin/python ipykernel`, then
`~/.local/share/jupynvim/venv/bin/python -m ipykernel install --user --name jupynvim-python --display-name 'Python (jupynvim)'`.
Use `:JupynvimKernel` to select it when a notebook names an unavailable kernel. Inline images require Kitty or Ghostty with
`set -g allow-passthrough on` in tmux; static PNG images need no ImageMagick. See `:checkhealth jupynvim` for diagnostics.

### Misc (`m`)
| Keys | Action |
|---|---|
| `mA` | Multicursor: add all matches |
| `mr` | Toggle rendered Markdown view (raw by default; Markdown files only) |

## Without leader

### Neo-tree

| Keys | Action |
|---|---|
| `<Enter>` / `l` | Open a file or expand a directory; DOCX/PPTX/XLSX files open in LibreOffice; PDF files open in the default viewer via `xdg-open` |

LibreOffice and `xdg-open` must be available in `PATH`. These files are launched in the background, so Neovim remains usable.
Other file types and the split/tab mappings keep their existing behavior.

### Windows
| Keys | Action |
|---|---|
| `<C-h/j/k/l>` | Move to left / down / up / right window |
| `<A-h/j/k/l>` | Resize: wider / shorter / taller / narrower |
| `<leader><Right>` / `<leader><Down>` | Vertical / horizontal split |

### Motion
| Keys | Action |
|---|---|
| `s` / `S` | Flash jump / Flash treesitter |
| `w` `e` `b` `ge` | Spider subword motions (camelCase, snake_case) |
| `<C-u>` `<C-d>` | Half-page scroll (smooth) |
| `<C-b>` `<C-f>` | Page scroll (smooth) |
| `<C-y>` `<C-e>` | Line scroll (smooth) |
| `zh` `zl` / `zH` `zL` | Horizontal scroll 10% / half window width (smooth; a count scrolls that many columns) |
| `zt` `zz` `zb` | Align cursor line to top / center / bottom |
| `[c` | Jump to parent treesitter context |
| `gd` `gD` `gi` `K` | LSP definition / declaration / implementation / hover |

### Editing
| Keys | Action |
|---|---|
| `<C-a>` | Select whole file |
| `<Esc>` | Clear search highlight |
| `J` (normal) | Join lines, cursor stays |
| `J` / `K` (visual) | Move selected lines down / up |
| `<` / `>` (visual) | Indent and keep selection |
| `p` (visual) | Paste without overwriting the register |
| `Z` / `gZ` (visual) | Surround selection / surround lines |
| `gc` / `gb` | Comment line / block (operator) |
| `grn` / `gra` / `grf` | LSP rename / code action (Neovim defaults) / format (formatter, falls back to LSP; normal and visual) |
| `q` | Close help, quickfix, man, notify and similar windows |
| `<S-Enter>` (command line) | Redirect the command output to a split (Noice) |

### Insert mode
| Keys | Action |
|---|---|
| `<A-f>` | NeoCodeium: accept suggestion |
| `<A-w>` / `<A-a>` | Accept word / line |
| `<A-e>` / `<A-r>` | Next / previous suggestion |
| `<A-c>` | Clear suggestion |
| `<C-l>` / `<C-h>` | Snippet: next / previous placeholder |

### Terminal
| Keys | Action |
|---|---|
| `<Esc>` | Leave terminal mode; then `<leader>t` hides the terminal |

## Multicursor

| Keys | Action |
|---|---|
| `<Up>` / `<Down>` | Add cursor above / below |
| `<M-Up>` / `<M-Down>` | Skip cursor above / below |
| `<leader>n` / `<leader>N` | Add cursor at next / previous match |
| `<leader>,` / `<leader>S` | Skip next / previous match |
| `<C-q>` | Toggle cursor at current position |
| `ga` + motion | Add cursors with an operator (e.g. `gaip`) |
| `<Ctrl>`+click | Add or remove cursor with the mouse |

While several cursors exist:

| Keys | Action |
|---|---|
| `<Left>` / `<Right>` | Select previous / next cursor |
| `<leader>x` | Delete main cursor |
| `<Esc>` | Re-enable cursors, or clear extra cursors |

## Notes

- Selection menus (`vim.ui.select`, such as the target list of `<leader>ur` / `ut` / `ud` or the Flutter device list) open the snacks picker: type to filter, move with the arrow keys or `<C-n>` / `<C-p>`, `<CR>` to pick, `<C-c>` or `<Esc>` twice to cancel.
- Marks use the default `marks.nvim` mappings (`m` plus a key, `dm` plus a key).
- `gc`, `gb`, `ys` and `yS` are operators and always wait for the next key.
- Diffview buffers are read-only. The old-revision side is renamed to a sibling path (`lua/config/diff_lsp.lua`) so running LSP clients attach and all LSP keymaps work there. `gf` in diffview opens the real file at the cursor line for editing; `Ctrl-o` walks back through that file's jumplist and finally returns to the exact diffview window and cursor where `gf` was pressed (each `gf` remembers its own origin, so repeated `gv` → `gf` nest correctly). The real file is locked only while its diffview tab is current, so it stays editable in the edit tab and its LSP keymaps are restored when you switch back. `gf` never overwrites a scratch tab such as the Flutter log (`<leader>rl`): it opens the file in the previous tab that holds a real file window, or in a new tab when there is none. Diffview windows start with an empty jumplist, so `Ctrl-o` inside diffview never swaps the diff window to an unrelated buffer.
- Merge conflicts: `:DiffviewOpen` shows OURS | result | THEIRS. The result (middle) stays editable; `<leader>co` / `ct` / `cb` / `ca` pick ours / theirs / base / all for the block under the cursor, `<leader>cO` / `cT` / `cB` / `cA` for the whole file, `]x` / `[x` jump between conflicts (diffview buffers only). If the result cursor is outside a block, the block keys jump to the next block and notify instead of acting; press again to apply.
- `q` closes diffview from every window, including the empty placeholder windows shown when there is nothing left to diff (for example after every change was committed elsewhere).
- In diffview (file panel, file history panel or diff windows), `r` toggles the panel width between 35 and 60 columns so long file names are fully visible; the diff windows share the remaining width equally. The file history panel sits on the left, side by side with the diff windows.
- Vietnamese input (ibus or fcitx5, detected by `im-select.nvim`, `lua/plugins/im_select_nvim.lua`): leaving Insert mode (and once at startup) switches the input method to English so Normal-mode keymaps are never processed by the Vietnamese engine; entering Insert restores the engine you were using. Opening the command line does not touch the engine, and quitting nvim does not restore it. ibus engines are global (other windows also see English while nvim sits in Normal mode); fcitx5 keeps the state per window by default.
- To check conflicts after changing keymaps, load all plugins in headless Neovim, dump
  `nvim_get_keymap` for each mode, and look for duplicate or prefix-overlapping `lhs`.
