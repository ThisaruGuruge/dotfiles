# Neovim Keybindings Cheat Sheet

**Leader**: `<Space>` | **Modes**: `n` = Normal, `i` = Insert, `v` = Visual

## Keybinding Conventions

This configuration follows standard Vim/Neovim conventions:

| Pattern     | Purpose               | Examples                                                                                                            |
| :---------- | :-------------------- | :------------------------------------------------------------------------------------------------------------------ |
| `g*`        | Navigation (go to...) | `gd` (definition), `grr` (references), `gri` (implementation)                                                       |
| `<Space>g*` | Git operations        | `<Space>gs` (stage), `<Space>gp` (preview), `<Space>gg` (LazyGit), `<Space>gv` (branch diff)                        |
| `<Space>l*` | LSP actions           | `<Space>lr` (rename), `<Space>la` (actions), `<Space>lf` (format), `<Space>lq` (buf qf), `<Space>lW` (workspace qf) |
| `<Space>f*` | Find/Search           | `<Space>ff` (files), `<Space>fg` (grep), `<Space>fb` (buffers), `<Space>fy` (clipboard history)                     |
| `[` / `]`   | Previous/Next         | `[d` (prev diagnostic), `]c` (next git hunk)                                                                        |

---

## Dashboard (Start Screen)

The dashboard appears when opening Neovim without arguments. Press the shortcut key to jump to an action:

| Key | Action                     |
| :-- | :------------------------- |
| `f` | Find File                  |
| `r` | Recent Files               |
| `g` | Live Grep                  |
| `e` | File Explorer              |
| `s` | Restore session            |
| `l` | Open Lazy (plugin manager) |
| `q` | Quit                       |

---

## Quick Help

| Key              | Mode | Action                                     |
| :--------------- | :--- | :----------------------------------------- |
| `<Space>?`       | `n`  | **Show ALL keybindings** (fuzzy search)    |
| `<Space><Space>` | `n`  | **Show leader commands** (which-key popup) |

**Tip**: Press `<Space>` and wait 1 second - which-key will automatically show all available commands!

---

## Search & Find (Telescope)

| Key         | Mode | Action                                                                                      |
| :---------- | :--- | :------------------------------------------------------------------------------------------ |
| `<Space>ff` | `n`  | Find files in project                                                                       |
| `<Space>fg` | `n`  | Live grep: `pattern  filetype  glob` (double-space separated, only the pattern is required) |
| `<Space>fb` | `n`  | Find buffers (open files)                                                                   |
| `<Space>fh` | `n`  | Find help tags                                                                              |
| `<Space>fr` | `n`  | Recent files                                                                                |
| `<Space>fw` | `n`  | Find word under cursor                                                                      |
| `<Space>fs` | `n`  | Search in the current buffer                                                                |
| `<Space>fS` | `n`  | Search symbols (workspace, e.g. `Engine` struct)                                            |
| `<Space>fk` | `n`  | Find keymaps                                                                                |
| `<Space>fy` | `n`  | Clipboard history (yank ring)                                                               |
| `<Space>ft` | `n`  | Find TODO comments                                                                          |
| `<Space>en` | `n`  | Find files in the Neovim config                                                             |
| `<Space>ep` | `n`  | Find files in installed plugins                                                             |
| `<C-p>`     | `n`  | Find git files                                                                              |

Inside the clipboard history picker (`<Space>fy`):

| Key     | Mode   | Action                                                   |
| :------ | :----- | :------------------------------------------------------- |
| `<C-y>` | insert | Paste after cursor                                       |
| `<C-d>` | insert | Delete entry from history                                |
| `p`     | normal | Paste after cursor                                       |
| `P`     | normal | Paste before cursor (there is no insert-mode equivalent) |
| `dd`    | normal | Delete entry from history                                |

`<C-p>` and `<C-k>` keep their usual Telescope meaning in this picker.

---

## File Navigation (Yazi)

| Key         | Mode | Action                         |
| :---------- | :--- | :----------------------------- |
| `<Space>or` | `n`  | Open yazi in working directory |
| `<Space>oc` | `n`  | Open yazi at current file      |
| `<Space>oy` | `n`  | Resume last yazi session       |

Yazi opens as a floating terminal file manager. Inside the floating window:

- `<C-v>` - Open in vertical split
- `<C-x>` - Open in horizontal split
- `<C-t>` - Open in new tab
- `<C-q>` - Send to quickfix list
- `<C-s>` - Search directory (Telescope)
- `<C-y>` - Copy relative file paths

See `docs/YAZI_KEYBINDINGS.md` for the full yazi keybinding reference.

---

## Git Operations

### LazyGit (Git UI)

| Key         | Mode | Action       |
| :---------- | :--- | :----------- |
| `<Space>gg` | `n`  | Open LazyGit |

### Diffview (branch review & history)

| Key         | Mode | Action                                                              |
| :---------- | :--- | :------------------------------------------------------------------ |
| `<Space>gv` | `n`  | Branch vs the default branch (merge-base diff: only what you added) |
| `<Space>gh` | `n`  | History of the current file                                         |
| `<Space>gH` | `n`  | History of the whole repo                                           |

`q` closes Diffview; `<Tab>` / `<S-Tab>` step through files.

**Inside LazyGit:**

- `q` - Quit LazyGit
- `Space` - Stage/unstage
- `c` - Commit
- `P` - Push
- `p` - Pull
- `Enter` - View details
- `?` - Show all keybindings

### Gitsigns (Hunks)

| Key         | Mode     | Action                        |
| :---------- | :------- | :---------------------------- |
| `]c`        | `n`      | Next hunk                     |
| `[c`        | `n`      | Previous hunk                 |
| `<Space>gs` | `n`, `v` | Stage hunk                    |
| `<Space>gr` | `n`, `v` | Reset hunk                    |
| `<Space>gS` | `n`      | Stage buffer                  |
| `<Space>gu` | `n`      | Undo stage hunk               |
| `<Space>gR` | `n`      | Reset buffer                  |
| `<Space>gp` | `n`      | Preview hunk                  |
| `<Space>gt` | `n`      | Toggle deleted lines (inline) |
| `<Space>gb` | `n`      | Blame line                    |
| `<Space>gd` | `n`      | Diff this                     |
| `<Space>gD` | `n`      | Diff this ~                   |

---

## LSP (Code Intelligence)

### Navigation

| Key   | Mode | Action                                    |
| :---- | :--- | :---------------------------------------- |
| `gd`  | `n`  | Go to definition                          |
| `gD`  | `n`  | Go to declaration                         |
| `grr` | `n`  | References (Telescope)                    |
| `gri` | `n`  | Implementations (Telescope)               |
| `grt` | `n`  | Type definitions (Telescope)              |
| `grn` | `n`  | Rename (built-in)                         |
| `gra` | `n`  | Code action (built-in)                    |
| `gO`  | `n`  | Document symbols (opens in location list) |
| `K`   | `n`  | Hover documentation                       |

### Actions

| Key         | Mode | Action                                                             |
| :---------- | :--- | :----------------------------------------------------------------- |
| `<Space>lr` | `n`  | Rename symbol                                                      |
| `<Space>la` | `n`  | Code actions                                                       |
| `<Space>lf` | `n`  | Format buffer                                                      |
| `<Space>ld` | `n`  | Show diagnostics                                                   |
| `<Space>lq` | `n`  | Buffer diagnostics to quickfix (spell excluded, jumps to first)    |
| `<Space>lW` | `n`  | Workspace diagnostics to quickfix (spell excluded, jumps to first) |
| `<Space>lh` | `n`  | Toggle inlay hints                                                 |
| `<Space>lc` | `n`  | Run codelens under the cursor                                      |
| `[d`        | `n`  | Previous diagnostic                                                |
| `]d`        | `n`  | Next diagnostic                                                    |

### Spell & Grammar Checking

Dedicated keybindings that jump only between spell/grammar diagnostics, skipping all code errors and warnings.

| Key         | Mode | Action                                     |
| :---------- | :--- | :----------------------------------------- |
| `<Space>zn` | `n`  | Next spell/typo issue                      |
| `<Space>zp` | `n`  | Previous spell/typo issue                  |
| `<Space>zf` | `n`  | Fix at cursor (code action menu)           |
| `<Space>zu` | `n`  | Add word to user dictionary (global)       |
| `<Space>zw` | `n`  | Add word to workspace dictionary (project) |
| `<Space>zi` | `n`  | Ignore this Harper lint (persisted)        |
| `<Space>th` | `n`  | Toggle Harper diagnostics (buffer)         |

- `harper-ls` — grammar + spell in comments and Markdown (warnings)
- `typos-lsp` — typos in identifiers/strings/comments, e.g. `getRepsone` → `getResponse` (hints)
- `<Space>zu` / `<Space>zw` auto-apply without a menu — one keystroke to silence a false positive
- `<Space>zi` suppresses a specific harper grammar diagnostic persistently (survives restarts)

---

## Quickfix & Location List

| Key  | Mode | Action                      |
| :--- | :--- | :-------------------------- |
| `]q` | `n`  | Next quickfix item          |
| `[q` | `n`  | Previous quickfix item      |
| `]Q` | `n`  | Last quickfix item          |
| `[Q` | `n`  | First quickfix item         |
| `]l` | `n`  | Next location-list item     |
| `[l` | `n`  | Previous location-list item |
| `]L` | `n`  | Last location-list item     |
| `[L` | `n`  | First location-list item    |

`gO` (LSP document symbols) populates the **location list**, not the quickfix list — use `]l`/`[l`, not `]q`/`[q`, to navigate it.

---

## Completion (Insert Mode)

| Key         | Mode | Action                     |
| :---------- | :--- | :------------------------- |
| `<C-Space>` | `i`  | Trigger completion         |
| `<Tab>`     | `i`  | Next item / Expand snippet |
| `<S-Tab>`   | `i`  | Previous item              |
| `<CR>`      | `i`  | Confirm selection          |
| `<C-e>`     | `i`  | Abort completion           |
| `<C-b>`     | `i`  | Scroll docs up             |
| `<C-f>`     | `i`  | Scroll docs down           |

---

## Code Outline (aerial.nvim)

| Key         | Mode | Action                  |
| :---------- | :--- | :---------------------- |
| `<Space>ta` | `n`  | Toggle outline sidebar  |
| `[[`        | `n`  | Jump to previous symbol |
| `]]`        | `n`  | Jump to next symbol     |

---

## Line Movement

| Key | Mode | Action                   |
| :-- | :--- | :----------------------- |
| `J` | `v`  | Move selected lines down |
| `K` | `v`  | Move selected lines up   |

---

## Multiple Cursors

| Key          | Mode     | Action                                      |
| :----------- | :------- | :------------------------------------------ |
| `Q`          | `n`      | Add or remove a cursor (macro replay: `@@`) |
| `Q`          | `v`      | Cursor on each selected line                |
| `zq{motion}` | `n`, `v` | Cursor at each match (`zq*` for the word)   |
| `q=`         | `n`      | Follow mode: motions move every cursor      |
| `]C` / `[C`  | `n`      | Next / previous cursor (`]CQ` removes one)  |
| `gQ`         | `n`      | Restore the last cursors                    |
| `<Esc>`      | `n`      | Clear all cursors                           |

**Rename a word everywhere:** `zq*`, then `ciw`, type the new word, `<Esc>`.

---

## Treesitter (Selection)

| Key    | Mode     | Action                   |
| :----- | :------- | :----------------------- |
| `<CR>` | `n`, `v` | Init/Increment selection |
| `<BS>` | `v`      | Decrement selection      |

---

## Undo History

| Key         | Mode | Action                                |
| :---------- | :--- | :------------------------------------ |
| `<Space>tu` | `n`  | Toggle Undotree (visual undo history) |

Persistent undo (`undofile`) is on, except for files that hold secrets (`.env` files, keys and certificates, `credentials*`, `.netrc`, `.npmrc`, `.pypirc`, `.git-credentials`, `gradle.properties`, `*.tfvars`, Ballerina `Config.toml`): those get no undo file, so their text is never written unencrypted to the undo directory (`lua/thisarug/init.lua`).

## Sessions (persistence.nvim)

One session per working directory and git branch, saved on exit. Nothing is restored automatically. A session is only written with two or more real buffers open (a quick `nvim file` won't overwrite it); terminals are not saved and an open Diffview is closed first.

| Key         | Mode | Action                                   |
| :---------- | :--- | :--------------------------------------- |
| `<Space>qs` | `n`  | Restore the session for this directory   |
| `<Space>ql` | `n`  | Restore the last session (any directory) |
| `<Space>qd` | `n`  | Don't save the current session on exit   |

## Markdown Rendering (render-markdown.nvim)

| Key         | Mode | Action                    |
| :---------- | :--- | :------------------------ |
| `<Space>tm` | `n`  | Toggle markdown rendering |

## Terminal

| Key         | Mode | Action          |
| :---------- | :--- | :-------------- |
| `<Space>tt` | `n`  | Toggle terminal |

`<C-\>` is not a terminal toggle: it is vim-tmux-navigator's "previous pane".

`<Space>tt` is normal-mode only. To hide the float from inside the terminal, press `<C-\><C-n>` then `<Space>tt`, or `exit` the shell.

## Line Wrap

| Key         | Mode | Action                                       |
| :---------- | :--- | :------------------------------------------- |
| `<Space>tw` | `n`  | Toggle wrap                                  |
| `<Space>tv` | `n`  | Toggle the current line's wrapped diagnostic |

---

## Debugging (nvim-dap)

Works for every configured debugger — Go, Python, Ballerina.

F-key equivalents for stepping mid-session:

| Key     | Mode | Action                   |
| :------ | :--- | :----------------------- |
| `F5`    | `n`  | Continue / start session |
| `F10`   | `n`  | Step over                |
| `F7`    | `n`  | Step into                |
| `F8`    | `n`  | Step out                 |
| `F6`    | `n`  | Terminate session        |

| Key         | Mode   | Action                   |
| :---------- | :----- | :----------------------- |
| `<Space>db` | `n`    | Toggle breakpoint        |
| `<Space>dB` | `n`    | Conditional breakpoint   |
| `<Space>dp` | `n`    | Log point                |
| `<Space>dc` | `n`    | Continue / start (`F5`)  |
| `<Space>do` | `n`    | Step over (`F10`)        |
| `<Space>di` | `n`    | Step into (`F7`)         |
| `<Space>dO` | `n`    | Step out (`F8`)          |
| `<Space>dC` | `n`    | Run to cursor            |
| `<Space>dq` | `n`    | Terminate session (`F6`) |
| `<Space>dR` | `n`    | Restart session          |
| `<Space>dl` | `n`    | Run last configuration   |
| `<Space>dr` | `n`    | Toggle REPL              |
| `<Space>du` | `n`    | Toggle DAP UI            |
| `<Space>de` | `n, v` | Evaluate expression      |
| `<Space>dw` | `n, v` | Watch expression         |

Go-only (buffer-local to `.go` files):

| Key         | Mode | Action                              |
| :---------- | :--- | :---------------------------------- |
| `<Space>dt` | `n`  | Debug nearest test                  |
| `<Space>dT` | `n`  | Debug last test                     |
| `<Space>da` | `n`  | Attach to a remote `dlv --headless` |

In the UI panes, each pane binds only the actions that suit it: `<CR>` expands
in Scopes and Watches, `o` jumps to the frame in Stacks and to the breakpoint in
Breakpoints, `e` edits a value live, `d` removes, `t` toggles. Long values pop
into a hover window when the cursor lands on them. The REPL is not docked —
`<Space>dr` slides it in.

### Go walkthroughs

**Debug a test** — put the cursor inside a `func TestX(t *testing.T)` and hit
`<Space>dt`. Delve builds the test binary, the UI opens, and execution stops at
your breakpoints. Step with `F10`/`F7`/`F8`.

**Debug a CLI with arguments** — set a breakpoint (`<Space>db`) anywhere,
including deep in an `internal/` package, then `<Space>dc` → _Debug program
(arguments)_ and type them:

```text
Program arguments: stow zsh -s ~/projects/personal/dotfiles -d ~
```

The prompt is pre-filled with whatever you typed last time, and `<Space>dl`
replays the run. The binary launched is the module's `main` package (found via
`go.mod` + `go list`), not the current file's directory — so the file you have
open is irrelevant. Several `cmd/*` binaries means one extra pick.

**Debug something that reads stdin / runs in a container / runs elsewhere** —
nvim can't hand a launched process a terminal, so start delve yourself:

```sh
dlv debug --headless --listen=127.0.0.1:38697 --accept-multiclient -- stow zsh
```

It compiles and then waits. In nvim, `<Space>da`, accept the default address,
and your breakpoints sync over; `<Space>dc` starts it. The program has a real
TTY in the terminal where delve is running, so prompts and output work
normally.

> Delve is installed by Mason, not Homebrew. After a Go upgrade delve may
> refuse to run ("version of Go is too new") — `:MasonUpdate`, then reinstall
> `delve`.

---

## Go (gopher.nvim)

Buffer-local to `.go` files. Binaries come from Mason on first use.

| Key         | Mode | Action                                     |
| :---------- | :--- | :----------------------------------------- |
| `<Space>Ge` | `n`  | Insert an `if err != nil` guard            |
| `<Space>Gj` | `n`  | Add `json` struct tags                     |
| `<Space>GJ` | `n`  | Remove `json` struct tags                  |
| `<Space>Gy` | `n`  | Add `yaml` struct tags                     |
| `<Space>GY` | `n`  | Remove `yaml` struct tags                  |
| `<Space>Gt` | `n`  | Add `toml` struct tags                     |
| `<Space>GT` | `n`  | Remove `toml` struct tags                  |
| `<Space>Gi` | `n`  | Generate interface method stubs            |
| `<Space>Gc` | `n`  | Generate a doc comment                     |
| `<Space>Ga` | `n`  | Generate a test for the function at cursor |
| `<Space>GA` | `n`  | Generate tests for the whole file          |
| `<Space>Gs` | `n`  | Turn JSON into a struct                    |
| `<Space>Gm` | `n`  | `go mod tidy`                              |

`<Space>Ge` reads the enclosing function's return types, so it writes
`return nil, err` in a `(*Config, error)` function rather than a bare `return`.
Put the cursor on the line that produced the `err`.

Tag keys: the letter is the format (`j`son, `y`aml, `t`oml), the capital
removes it. Tags stack — `<Space>Gj` then `<Space>Gy` gives a field both.
Any other tag name: `:GoTagAdd db`, `:GoTagRm mapstructure`, etc.

---

## Testing (neotest)

| Key         | Mode | Action                           |
| :---------- | :--- | :------------------------------- |
| `<Space>Tr` | `n`  | Run the nearest test             |
| `<Space>Tf` | `n`  | Run every test in the file       |
| `<Space>TA` | `n`  | Run every test in the project    |
| `<Space>Td` | `n`  | Debug the nearest test           |
| `<Space>TS` | `n`  | Stop the running test            |
| `<Space>Ts` | `n`  | Toggle the summary tree          |
| `<Space>To` | `n`  | Show output for the nearest test |
| `<Space>TO` | `n`  | Toggle the output panel          |
| `<Space>Tw` | `n`  | Toggle watch mode for the file   |

Adapters: Go (neotest-golang), Python (neotest-python, pytest) and JS/TS
(neotest-vitest) — the same keys drive all three. Go runs with
`-v -race -count=1`; `-count=1` defeats Go's test cache so a green result
always reflects the current code. `<Space>Td` debugs through the same
nvim-dap-go adapter as `<Space>dt` (debugpy for Python).

---

## Ballerina (ballerina.nvim)

Buffer-local — only active in `.bal` files.

| Key         | Mode | Action                      |
| :---------- | :--- | :-------------------------- |
| `<Space>br` | `n`  | Run (`:BallerinaRun`)       |
| `<Space>bb` | `n`  | Build (`:BallerinaBuild`)   |
| `<Space>bt` | `n`  | Test (`:BallerinaTest`)     |
| `<Space>bf` | `n`  | Format (`:BallerinaFormat`) |
| `<Space>bF` | `n`  | Toggle format-on-save       |

Standard LSP mappings (`gd`, `K`, `<Space>lr`, etc.) also work here. Diagnostics from Run/Test/Build land in the quickfix list.

---

## Practice

| Key         | Mode | Action               |
| :---------- | :--- | :------------------- |
| `<Space>vg` | `n`  | VimBeGood (practice) |

---

## Trouble (Diagnostics Panel)

| Key         | Mode | Action                       |
| :---------- | :--- | :--------------------------- |
| `<Space>xx` | `n`  | Toggle workspace diagnostics |
| `<Space>xX` | `n`  | Toggle buffer diagnostics    |
| `<Space>xr` | `n`  | Toggle LSP references        |
| `<Space>xl` | `n`  | Toggle location list         |
| `<Space>xq` | `n`  | Toggle quickfix list         |

## TODO Comments

| Key         | Mode | Action                        |
| :---------- | :--- | :---------------------------- |
| `]t`        | `n`  | Next TODO comment             |
| `[t`        | `n`  | Previous TODO comment         |
| `<Space>ft` | `n`  | Find TODOs (Telescope picker) |
| `<Space>xt` | `n`  | TODOs in Trouble panel        |

Highlighted keywords: `TODO`, `FIXME`, `HACK`, `NOTE`, `WARN`, `PERF`, `TEST`

---

## Text Objects (mini.ai)

mini.ai extends `a` (around) and `i` (inside) with smarter text object identifiers.

**Syntax**: `{operator}{a|i}{id}` — works with `d`, `c`, `y`, `v`, `=`, etc.

| Identifier        | Targets              | Common usage                                     |
| :---------------- | :------------------- | :----------------------------------------------- |
| `f`               | Function definition  | `daf` delete the function, `cif` change its body |
| `u`               | Function call        | `dau` delete the call, `ciu` change arguments    |
| `c`               | Class                | `dac` delete class, `vic` select its body        |
| `o`               | Block, if or loop    | `dao` delete around, `cio` change inside         |
| `d`               | Run of digits        | `cid` change a number                            |
| `a`               | Argument             | `dia` delete arg, `via` select arg               |
| `b`               | Any bracket `()[]{}` | `dib` delete inside, `cab` change around         |
| `q`               | Any quote `"'`` ` `` | `ciq` change inside, `yaq` yank around           |
| `t`               | HTML/XML tag         | `dit` delete inside tag                          |
| `(`, `[`, `{`     | Specific bracket     | `ci(` change inside parens                       |
| `"`, `'`, `` ` `` | Specific quote       | `ci"` change inside double quotes                |
| `?`               | Interactive pair     | Prompted — type any pair                         |

**Tip**: Add a count to target outer scopes — `2daf` deletes the 2nd enclosing function definition.

`an`/`in` pick the next object, `aL`/`iL` the previous one. `al` (whole buffer) and `il` (line without indent) are Neovim built-ins.

---

## Flash (Jump/Motion)

| Key              | Mode          | Action                                           |
| :--------------- | :------------ | :----------------------------------------------- |
| `s` + type chars | `n`, `x`, `o` | Flash Jump — type 2+ chars, pick a label to jump |
| `S`              | `n`, `x`, `o` | Flash Treesitter — select treesitter node        |
| `r`              | `o`           | Remote Flash (operator-pending)                  |
| `R`              | `o`, `x`      | Treesitter Search                                |

Flash also enhances:

- `/` and `?` search — jump labels appear on matches
- `f`, `t`, `F`, `T` — character motions get labels when multiple matches exist

**Common combos:**

- `s` + `gr` + label → jump to the word "green"
- `d` + `s` + `gr` + label → delete from cursor to the word "green"
- Jump first with `s`, then `diw` to delete the word under cursor

---

## Subword Motion (nvim-spider)

Overrides `w`/`e`/`b`/`ge` to stop at subword boundaries — camelCase, PascalCase, snake_case, SCREAMING_SNAKE_CASE — instead of jumping the whole identifier.

| Key  | Mode          | Action                  |
| :--- | :------------ | :---------------------- |
| `w`  | `n`, `o`, `x` | Next subword start      |
| `e`  | `n`, `o`, `x` | End of subword          |
| `b`  | `n`, `o`, `x` | Previous subword start  |
| `ge` | `n`, `o`, `x` | End of previous subword |

**Example:** on `myPascalCaseVariable`, `w` stops at `Pascal`, `Case`, `Variable` in turn instead of skipping to the next identifier.

---

## Marks (marks.nvim)

Adds sign-column indicators and extra navigation on top of Vim's built-in marks. `ma` still sets mark `a`, `` `a `` / `'a` still jump to it, `dma` still deletes it.

| Key         | Mode | Action                            |
| :---------- | :--- | :-------------------------------- |
| `m,`        | `n`  | Set next available lowercase mark |
| `m;`        | `n`  | Toggle mark on current line       |
| `dm-`       | `n`  | Delete all marks on current line  |
| `dm<space>` | `n`  | Delete all marks in buffer        |
| `m]`        | `n`  | Jump to next mark                 |
| `m[`        | `n`  | Jump to previous mark             |
| `m:`        | `n`  | Preview mark                      |

---

## Essential Vim Motions

### Movement (Normal Mode)

| Key       | Action                  |
| :-------- | :---------------------- |
| `h/j/k/l` | Left/Down/Up/Right      |
| `w`       | Next word               |
| `b`       | Previous word           |
| `e`       | End of word             |
| `0`       | Start of line           |
| `^`       | First non-blank         |
| `$`       | End of line             |
| `gg`      | Top of file             |
| `G`       | Bottom of file          |
| `{` / `}` | Previous/Next paragraph |
| `<C-d>`   | Half page down          |
| `<C-u>`   | Half page up            |
| `<C-o>`   | Jump back               |
| `<C-i>`   | Jump forward            |

### Editing

| Key     | Mode | Action               |
| :------ | :--- | :------------------- |
| `i`     | `n`  | Insert before cursor |
| `a`     | `n`  | Insert after cursor  |
| `I`     | `n`  | Insert at line start |
| `A`     | `n`  | Insert at line end   |
| `o`     | `n`  | New line below       |
| `O`     | `n`  | New line above       |
| `dd`    | `n`  | Delete line          |
| `yy`    | `n`  | Yank (copy) line     |
| `p`     | `n`  | Paste after          |
| `P`     | `n`  | Paste before         |
| `u`     | `n`  | Undo                 |
| `<C-r>` | `n`  | Redo                 |
| `v`     | `n`  | Visual mode          |
| `V`     | `n`  | Visual line mode     |
| `<C-v>` | `n`  | Visual block mode    |

---

## File Operations

| Key         | Mode | Action              |
| :---------- | :--- | :------------------ |
| `:w`        | `n`  | Save file           |
| `:q`        | `n`  | Quit                |
| `:wq`       | `n`  | Save and quit       |
| `:q!`       | `n`  | Quit without saving |
| `:e <file>` | `n`  | Edit file           |

---

## Pro Tips

1. **Discover Keybindings**: Press `<Space>?` for searchable list or `<Space><Space>` for visual menu
2. **Which-Key Auto-popup**: Press `<Space>` and wait 1 second → shows all available commands
3. **LSP Documentation**: Use `K` on any function/variable to see docs instantly
4. **Git UI**: `<Space>gg` opens full LazyGit interface (like Magit for Emacs)
5. **Navigation**: `gd` (definition), `grr` (references), `gri` (implementation), `grt` (type definition) - the last three open Telescope pickers
6. **Completion**: Just start typing in insert mode, `<Tab>` to navigate suggestions
