# Neovim customizations

A guide to the configuration changes made during our setup sessions, plus the existing custom plugins they work with. Checked against the local config on 2026-12-12. This describes the current state; older experiments are recorded in the Obsidian handoff.

The home config (`~/.config/nvim`) is the source of truth. Its mirror is `~/source_codes/my.dotfiles/nvim`. Edit home first, then copy changed files to the mirror, including `lazy-lock.json` when it changes. Preserve the mirror’s original `README.md` bookmarks. Restart Neovim after changing startup configuration.

**Key notation:** `Space` is the leader; uppercase letters require Shift. Shortcuts below use Normal mode unless another mode is specified.

## Contents

- [Files and responsibilities](#files-and-responsibilities)
- [Python: ty, Ruff, environments, and Rope fallback](#python-ty-ruff-environments-and-rope-fallback)
- [Formatting with Darker](#formatting-with-darker)
- [Hints only on the current line](#hints-only-on-the-current-line)
- [Copy a Python class reference](#copy-a-python-class-reference)
- [Git tools and GitUI appearance](#git-tools-and-gitui-appearance)
- [Larger shortcut popup and longer notifications](#larger-shortcut-popup-and-longer-notifications)
- [Sessions, Treesitter, and refactoring fixes](#sessions-treesitter-and-refactoring-fixes)
- [Existing custom setup retained](#existing-custom-setup-retained)
- [Terminal font and Persian rendering](#terminal-font-and-persian-rendering)
- [Neovim upgrade and rollback](#neovim-upgrade-and-rollback)
- [Checks and documentation](#checks-and-documentation)

## Files and responsibilities

Paths in this table are relative to the Neovim config directory.

| File | Responsibility |
| --- | --- |
| `lua/config/options.lua` | Python server selector, session-local options, existing persistent undo |
| `lua/plugins/ty.lua` | Active ty server, auto-import, Ruff, environment callback |
| `lua/config/python_env.lua` | Discover the environment for ty per project |
| `lua/plugins/python.lua` | Saved pylsp/Rope setup, Mason tools, Darker, vim-test |
| `rope/config.py` | Exclude virtualenv directories from Rope’s source index |
| `lua/plugins/inlay-hints.lua` | Load current-line hint customization |
| `lua/config/current_line_hints.lua` | Cache and filter native LSP inlay hints |
| `lua/config/keymaps.lua` | Register `gY` |
| `lua/config/class_reference.lua` | Resolve and copy a dotted Python class reference |
| `lua/plugins/gitui.lua` | GitUI terminal shortcuts alongside Neogit |
| `lua/plugins/which-key.lua` | Wide Modern shortcut popup |
| `lua/plugins/notifications.lua` | Five-second notification defaults |
| `lua/plugins/base.lua` | Treesitter parser directory and language list |
| `lua/plugins/refactoring.lua` | Legacy API pin, refactor mappings, repaired picker |
| `lua/plugins/neogit.lua` | Existing Neogit entrypoint and Diffview integration |
| `lua/plugins/{aerial,autosave,autosession,dap,telescope}.lua` | Existing custom integrations retained |
| `lua/config/lazy.lua` | LazyVim bootstrap and plugin update behavior |
| `init.lua` | Bootstrap, UTF-8, Tokyo Night |
| `lazy-lock.json` | Saved plugin revisions |

`lua/plugins/example.lua` returns an empty spec immediately. Its example plugins and settings are inactive. `lua/config/autocmds.lua` currently contains only comments.

## Python: ty, Ruff, environments, and Rope fallback

### Active setup

We switched the Python language engine to **ty** while preserving the previous pylsp/Rope configuration. ty handles navigation, completion, type analysis, and auto-import. Ruff remains a separate server for linting and fixes; Conform/Darker formats Python.

`lua/config/options.lua` selects the engine:

```lua
vim.g.python_lsp = "ty"
```

`lua/plugins/ty.lua` runs `{ "ty", "server" }` through PATH, with auto-import enabled and diagnostics limited to open files. ty is an external executable, not an additional Neovim plugin. It was installed with `uv tool install ty==1.3.0`; its Mason management is disabled. Mason still ensures `python-lsp-server` and `ruff`, allowing the old setup to remain available. Mason loads at startup to expose its executables early. Mason repository references were corrected to `mason-org/mason.nvim`.

### Dynamic environment selection

`lua/config/python_env.lua` checks, in order:

1. A valid activated `$VIRTUAL_ENV`.
2. `.venv-core`, `.venv`, then `venv` directly under the language server’s project root.
3. Exactly one other immediate child directory containing `pyvenv.cfg` and executable `bin/python`.

Multiple arbitrary candidates produce a warning and leave discovery to ty. With no candidate, discovery is also left to ty. The helper does not recursively search for environments. Activate a nested or external environment before starting Neovim when necessary.

The environment names are relative preferences, not absolute project paths. The implementation uses Unix virtualenv layout (`bin/python`). To change the priority, edit the name list in this helper.

### Restore pylsp/Rope

Set the selector to `"pylsp"`, mirror the edit, and restart Neovim. This disables ty and enables the saved pylsp settings. Ruff and Darker remain configured.

The fallback keeps Rope completion and auto-import enabled, with pycodestyle enabled at a maximum line length of 120. Other configured pylsp lint/format plugins are disabled to avoid overlapping providers. Rope can be slower and previously encountered cache locks. It also missed the standard-library `Decimal` re-export in targeted tests; ty returned the expected `from decimal import Decimal` completion.

On pylsp initialization, `python.lua` copies `rope/config.py` into the project’s `.ropeproject/nvim/config.py` and uses that directory as Rope’s cache. This is a deliberate write into each project when using the fallback. The template retains existing ignored resources and detects virtualenv directories by `pyvenv.cfg`, pruning their contents from source indexing without following directory symlinks. Earlier cache files are preserved. Restart after adding an environment so exclusions are rediscovered.

### Django dynamic attributes

We tested `django-stubs==6.1.3` in an isolated environment: it resolved the reported Django/DRF `.objects` diagnostics while retaining an intentionally invalid attribute error. That test did **not** install stubs into the project environment. Install appropriate stubs in the environment selected by ty, then restart the LSP; do not hide all missing-attribute diagnostics globally. See the Obsidian ty note for the recorded test and dependency dry run.

## Formatting with Darker

We repaired the previous custom Darker invocation by returning to Conform’s built-in Darker arguments and stdin handling. The custom executable lookup remains in `lua/plugins/python.lua`:

1. `$VIRTUAL_ENV/bin/darker`, if set and available.
2. Project-relative `.venv-core/bin/darker`, `.venv/bin/darker`, or `venv/bin/darker`, using Conform’s directory-ancestry lookup.
3. `darker` on PATH as fallback.

This lookup is separate from ty’s environment helper: arbitrary environment names require activation for Darker. It avoids prematurely choosing a broken global Darker launcher found during troubleshooting.

Use **Space c f** with the Python source window focused. `:ConformInfo` shows the formatter for the current buffer; Explorer is not a Python buffer. Keep Conform’s built-in argument handling when editing this configuration.

## Hints only on the current line

We added `lua/plugins/inlay-hints.lua` and `lua/config/current_line_hints.lua` so gray inferred-type and parameter labels appear only on the active cursor line.

The helper wraps the LSP inlay-hint response handler, caches the complete response, and passes only the active line’s hints to Neovim’s native handler. It copies results before passing them on because Neovim converts character offsets internally. Cursor movement reuses cached results without additional language-server requests. Buffer switches hide the previous buffer’s hints; cache entries are removed on buffer wipe or client detach.

**Space u h** still enables/disables hints. For two windows showing the same buffer, hints follow the active window’s cursor, since native hint extmarks belong to the buffer.

To restore normal all-line hints, remove `lua/plugins/inlay-hints.lua` from both configs and restart. The unused helper can then be removed too. This customization was tested with the installed Neovim 0.13 implementation; recheck it after future native hint API changes.

## Copy a Python class reference

We added **gY** (`g`, then Shift+y) to copy a class reference such as `package.module.ClassName` to the system clipboard. Put the cursor on the class definition or a reference to it. Existing **gy** retains Go to Type Definition.

`lua/config/keymaps.lua` calls `lua/config/class_reference.lua`. The helper asynchronously asks a definition-capable LSP (preferring ty), parses the target with Treesitter, and derives the module from `__init__.py`/`__init__.pyi` package boundaries. Nested classes and package initializer files are supported; multiple definitions prompt a choice.

Requirements and limits: Python files, an attached definition provider, the Python parser, and clipboard support. Classes inside functions, ambiguous namespace-package roots, and non-file definition URIs are rejected. The result is the definition path, which may differ from a public re-export path. It copies dotted references, not slash-separated file paths. No personal project paths are embedded.

To remove it, delete the `gY` mapping; the helper can then be removed.

## Git tools and GitUI appearance

We added GitUI alongside the existing Neogit, Gitsigns, and Diffview integrations.

| Shortcut | Action | Configuration |
| --- | --- | --- |
| Space g g | Open Neogit | `lua/plugins/neogit.lua` |
| Space g u | Open GitUI at the Git root, falling back to project root | `lua/plugins/gitui.lua` |
| Space g U | Open GitUI at the current working directory | `lua/plugins/gitui.lua` |
| Space g s | Git status picker | LazyVim/Snacks default |

GitUI runs in a Snacks floating terminal using `gitui` from PATH. The installed external binary was GitUI 0.28.1. No GitUI Vim-navigation keymap was installed: use its arrow keys and action bar. `q` returns to Neovim. For commits, Ctrl+e invokes an external editor; `:wq` applies when that editor is Vim/Neovim, not inside GitUI’s built-in message box. Ctrl+d submits from the built-in commit workflow.

We also added `~/.config/gitui/theme.ron`, mirrored at `gitui/theme.ron` in the dotfiles repository:

| Setting | Value | Purpose |
| --- | --- | --- |
| `cmdbar_bg` | `#1a1b26` | Dark shortcut-bar background |
| `command_fg` | `#e6e9ff` | Readable shortcut text |
| `disabled_fg` | `#929bbd` | Distinct disabled text |

Reopen GitUI after editing its theme. Remove the GitUI spec to remove only its added Neovim shortcuts; Neogit stays available. Remove the three theme overrides to restore GitUI’s default colors.

## Larger shortcut popup and longer notifications

`lua/plugins/which-key.lua` selects the **Modern** preset with width `0.95`, height `{ min = 18, max = 0.85 }`, padding `{ 1, 2 }`, and column widths from 30 to 50. `no_overlap = false` allows more popup space. This replaced the narrow corner layout after the earlier height-only adjustment was insufficient. Edit these values to resize it, or remove the spec to return to inherited defaults.

`lua/plugins/notifications.lua` sets Snacks notifier and Noice mini-view timeouts to **5000 ms**. Messages specifying their own timeout can override this. Edit either timeout independently, or remove the spec to restore defaults.

## Sessions, Treesitter, and refactoring fixes

- **Sessions:** added `localoptions` to `sessionoptions` in `options.lua` so buffer/window options survive restoration. Both the existing AutoSession and LazyVim Persistence integrations remain installed; this change did not combine them.
- **Treesitter:** `base.lua` explicitly installs parsers under `vim.fn.stdpath("data") .. "/site"`. Its language list covers Bash, HTML, JavaScript/TypeScript/TSX, JSON, Lua, Markdown, Python, query, regex, Vim, and YAML. Mason’s early loading makes its tree-sitter CLI discoverable.
- **Refactoring:** retained revision `74b608dfee827c2372250519d433cc21cb083407` because the configured calls use its legacy API. Repaired Visual-mode **Space r s** to call `select_refactor()`. The pin is intentional even after the Neovim upgrade; removing it requires migrating and testing the mappings.

Refactoring mappings retained in `lua/plugins/refactoring.lua`:

| Shortcut | Mode | Action |
| --- | --- | --- |
| Space r s | Visual | Refactor picker |
| Space r i | Normal / Visual | Inline variable |
| Space r b | Normal | Extract block |
| Space r f | Normal | Extract block to file |
| Space r f | Visual | Extract function |
| Space r F | Visual | Extract function to file |
| Space r x | Visual | Extract variable |
| Space r P | Normal | Debug print above |
| Space r p | Normal / Visual | Print variable |
| Space r c | Normal | Remove debug prints |

## Existing custom setup retained

These settings were already present or retained during our fixes; they are included so the complete custom configuration is understandable.

- **Persistent undo:** `options.lua` creates `stdpath("cache") .. "/undo"` and enables `undofile`. There is no dedicated UndoTree plugin. **Space s u** opens the inherited Snacks undo-history picker.
- **Outline:** `aerial.lua` uses LSP, Treesitter, and Markdown backends, guides, minimum width 28, and right-side placement. **Space o** toggles it.
- **Autosave:** `autosave.lua` loads on InsertLeave and saves on InsertLeave/TextChanged with 135 ms debounce. It writes the active buffer, subject to its modifiable/filetype condition. Scratch-buffer tests must disable autosave before editing fixtures.
- **AutoSession:** `autosession.lua` suppresses sessions in home, `~/Projects`, `~/Downloads`, and `/`.
- **Telescope:** `telescope.lua` builds/loads the native FZF extension (`make` required). Snacks remains the default file/text picker and Explorer.
- **Tests:** `python.lua` selects pytest and the Neovim terminal strategy. **Space T n/f/a/l/v** runs nearest/file/all/last tests or visits the last test. Uppercase **T** matters.
- **Debugger:** `dap.lua` integrates DAP UI and Python, opening/closing UI around debug sessions. F5 continues; F10/F11/F12 step over/into/out. **Space d b/B/l/r/c/u/x** toggles a breakpoint, sets a conditional breakpoint, adds a log point, opens the REPL, runs to cursor, toggles UI, or terminates. **Space d t/f/d** debugs a test method/class or repeats the last Python test debug action. The default adapter interpreter was missing `debugpy` during evaluation; the successful debug test used a temporary environment and did not repair that dependency.
- **Appearance/bootstrap:** `init.lua` sets UTF-8 and Tokyo Night. `lazy.lua` imports LazyVim and custom specs, checks updates without update notifications, and disables selected bundled runtime plugins. `version = false` allows current plugin commits; the lockfile records installed revisions and Refactoring has its explicit pin.

## Terminal font and Persian rendering

These are related setup changes outside the Neovim Lua configuration.

**Font:** GNOME Terminal’s default profile uses **Google Sans Code 13**, with the system font disabled. The repository helper `gnome-terminal/apply-font.sh` discovers the default profile dynamically using GSettings. Run it from the dotfiles root with:

```sh
sh gnome-terminal/apply-font.sh
```

Change the script’s font string to adjust size, then run it again. The font must already be installed. This affects the terminal profile, including shells; it is not a Neovim `guifont` option or a `.zshrc` setting. Previous profile settings were saved under `~/.local/state/terminal-font-backups/20261212-115305.json`.

**Persian:** you confirmed this session command fixed the displayed Persian strings in your terminal:

```vim
:set termbidi norightleft
```

We did not add it persistently to `options.lua`, and did not install an RTL plugin. If desired later, persistence requires adding the corresponding options. Terminal behavior remains relevant; the screenshot fix was user-confirmed rather than a full bidi editing test.

## Neovim upgrade and rollback

We upgraded the active user launcher to **Neovim 0.13.0** after testing with isolated config/data/state copies. `~/.local/bin/nvim` points to `~/.local/opt/nvim/0.13.0/bin/nvim`. The old 0.11.3 AppImage remains at `/usr/local/bin/nvim`. Launcher locations are deployment details, not hardcoded paths in the new Lua helpers.

The activation included tested nvim-dap/nvim-treesitter revisions, parser/query files, and the matching lockfile. Backup: `~/.local/state/nvim-upgrades/20261210-193718` (manifest, old config, executable, replaced plugins, and parser/query site).

A complete rollback must restore the matching plugin/parser state and lockfile as well as the old launcher. Simply running the old binary with the new Treesitter installation is not a complete rollback. After changing launchers in zsh, run `rehash`.

## Checks and documentation

Recorded checks included startup/plugin loading, ty/Ruff attachment, project definitions, Decimal auto-import acceptance through Blink, Python parsing, scratch-buffer Darker formatting, refactoring, pickers, GitUI opening/exiting, and session restoration. These establish the tested workflows, not every possible project or key combination. The current-line hint test also checked toggles, buffer switching, and zero extra requests on cursor movement.

Useful commands:

| Command | Purpose |
| --- | --- |
| `:Lazy` | Inspect plugins |
| `:Lazy restore` | Restore lockfile revisions |
| `:checkhealth vim.lsp` | Inspect language clients |
| `:ConformInfo` | Inspect formatting for the focused buffer |
| `:LspRestart` | Restart language servers after environment/dependency changes |

The companion Obsidian vault is `~/Documents/obsidian-vault/local-all-vault`. Under `Learn/nvim/`, see `Agent handoff.md` for test history and limits, `questions.md` for practical answers, `IDE actions - cheat sheet.md` for shortcuts, and `plugins/` for individual plugin notes. Those notes should be updated alongside behavior changes.
