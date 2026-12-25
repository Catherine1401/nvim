# Structure

```
init.lua          # entry point
install.sh        # installer
bin/              # helper executables put on PATH inside nvim (inkscape shim for SVG)
lua/config/       # options, keymaps, autocmds, lazy.nvim bootstrap, health check, feature modules (android_root, diff_*, flutter/, go/, just_*, window_focus)
lua/plugins/      # one file per plugin, auto-imported by lazy.nvim
scripts/check.lua # repo checks (file and function length, keymap conflicts, window focus via check_focus.lua)
docs/             # keymaps, install guide, demo assets
```
