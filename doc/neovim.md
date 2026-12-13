# Neovim Guide

Neovim handles editing, buffers, splits, LSP, search, and the floating terminal.

Leader key:

```txt
Space
```

## Editing

Pairs are inserted automatically in insert mode.

| Typed | Inserted |
| --- | --- |
| `(` | `()` |
| `[` | `[]` |
| `{` | `{}` |
| `'` | `''` |
| `"` | `""` |

HTML, JSX, and TSX tags are also closed automatically when Tree-sitter can identify the syntax.

## Clipboard over SSH

When Neovim runs over SSH, yanks use OSC 52 to copy to the local terminal's clipboard. The terminal and any tmux sessions must allow OSC 52. Paste using the terminal's paste shortcut.

## Buffers

A buffer is an open file.

| Key | Action |
| --- | --- |
| `Tab` | Next buffer |
| `Shift-Tab` | Previous buffer |
| `<leader><leader>` | Search open buffers |
| `<leader>bd` | Delete current buffer (preserves split layout) |
| `<leader>bo` | Delete other buffers |

## External Changes

Neovim does not watch files continuously. It checks for external changes when
it regains focus, when you enter a buffer, or shortly after you stop typing.

| Situation | Behavior |
| --- | --- |
| File changed on disk, no unsaved changes | Buffer reloads automatically |
| File changed on disk, buffer modified | `W12` warning; the buffer is not overwritten |
| File deleted on disk | Error message; the buffer content is kept |

When a conflict is reported, `:e!` reloads the disk version, while `:w` asks
for confirmation before overwriting the external changes. Neovim never merges
files automatically.

A file changed while Neovim is completely idle is detected at the next
keypress, focus change, or buffer switch.

## Splits

A split is a visible editor window.

When creating a split, the current buffer moves to the new pane (which receives focus) and the previously active buffer appears in the original pane.

Press `s` to start a split command.

| Key | Action |
| --- | --- |
| `sv` | Create vertical split |
| `ss` | Create horizontal split |
| `<leader>wq` | Close current split |
| `<leader>wo` | Keep only current split |
| `<leader>w=` | Equalize split sizes |

## Move Between Splits

These keys also move through tmux panes when there is no Neovim split in that direction.

| Key | Action |
| --- | --- |
| `Ctrl-h` | Move left |
| `Ctrl-j` | Move down |
| `Ctrl-k` | Move up |
| `Ctrl-l` | Move right |

## Resize Splits

| Key | Action |
| --- | --- |
| `<leader>wH` | Resize left |
| `<leader>wJ` | Resize down |
| `<leader>wK` | Resize up |
| `<leader>wL` | Resize right |

## File Explorer

Neo-tree is configured as a floating file explorer.

The floating explorer uses a visible blue double border.

| Key | Action |
| --- | --- |
| `<leader>e` | Toggle file explorer |
| `\` | Toggle file explorer |

Inside Neo-tree:

| Key | Action |
| --- | --- |
| `Enter` | Open file |
| `I` | Open file for inspection; remove it when it is no longer visible |
| `s` | Open in horizontal split |
| `S` | Open in vertical split |
| `y` | Copy (yank) file or directory to clipboard |
| `Y` | Copy file name, relative path, or absolute path to system clipboard |
| `x` | Cut file or directory to clipboard |
| `p` | Paste from clipboard |
| `<C-r>` | Clear clipboard |
| `q` | Close explorer |

The clipboard is shared across all Neovim instances via a state file, so a
file or directory yanked in one project can be pasted into another project.

## Search

| Key | Action |
| --- | --- |
| `f` | Jump to a visible character with Flash labels |
| `<leader>sf` | Find files |
| `<leader>sg` | Live grep project |
| `<leader>s.` | Recent files |
| `<leader>/` | Search current buffer |
| `<leader>sd` | Search diagnostics |

Press `f`, type the target character, then press the displayed label to jump directly to that location.

## Folds

Code folds are detected from Tree-sitter syntax. Files open with folds expanded by default.

| Key | Action |
| --- | --- |
| `za` | Toggle fold under cursor |
| `zA` | Toggle fold under cursor recursively |

## Markdown Preview

Markdown files open as plain text. The preview is opt-in and renders in the browser, not inside Neovim.

| Key | Action |
| --- | --- |
| `<leader>mp` | Open the preview in the browser |
| `<leader>mt` | Toggle the preview |
| `<leader>ms` | Stop the preview server |

The same actions are available as `:MarkdownPreview`, `:MarkdownPreviewToggle`, and `:MarkdownPreviewStop`.

The preview is served by a local HTTP server owned by Neovim. The page closes when the buffer is
hidden; the server keeps running and is reused for later previews, so on quit Neovim either stops it
immediately or returns the port to the system. A server can also be stopped early with `<leader>ms`
or `:MarkdownPreviewStop`.

## LSP Servers And Tools

Language servers, formatters, and linters are installed by Mason, outside this
repository. Missing ones are installed automatically when Neovim starts, based on
the `servers` table and the tool list in `lua/plugins/lsp.lua`.

A package installed by hand from `:Mason` stays local to that machine. Add it to
`lua/plugins/lsp.lua` to get it everywhere. Mason package versions are not locked.

## LSP Navigation

C and C++ use clangd for language server features. Project-aware diagnostics and
navigation work best when the project provides a `compile_commands.json` file.

Python uses pyright. The interpreter is resolved from the nearest `.venv` or
`venv` directory found upward from the project root, so project dependencies
resolve without manual configuration. Projects without a venv fall back to
pyright's default interpreter resolution.

Ruff runs alongside pyright and provides lint diagnostics and code actions (`gra`)
such as organizing imports and fixing violations. It reads the project's Ruff
configuration.

| Key | Action |
| --- | --- |
| `gd` | Go to definition |
| `gr` | Show references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `gD` | Go to TypeScript source definition when vtsls is attached |
| `gO` | Show document symbols |
| `gW` | Show workspace symbols |
| `K` | Show LSP hover documentation |

LSP hover, signature help, command messages, and long messages are displayed through noice.nvim popups.

## Completion

Completion is provided by blink.cmp.

| Key | Action |
| --- | --- |
| `Ctrl-Space` | Open completion menu or documentation |
| `Ctrl-n` / `Ctrl-p` | Select next / previous item |
| `Enter` | Accept selected completion |
| `Ctrl-e` | Hide completion menu |

Completion sources include LSP, paths, snippets, and current buffer words.

## Floating Terminal

| Key | Action |
| --- | --- |
| `<leader>tt` | Toggle floating terminal |
| `Esc Esc` | Leave terminal mode |

The floating terminal uses a smart size: 80% of the window on small screens, capped on large screens.

## Git

| Key or command | Action |
| --- | --- |
| `<leader>gg` | Open LazyGit in a floating terminal |
| `:LazyGit` | Open LazyGit in a floating terminal |
| `<leader>gb` | Show a large Git blame window with commit details and diff |
| `<leader>gB` | Toggle inline Git blame for the current line |
| `<leader>gp` | Preview current Git hunk |
| `<leader>gs` | Stage current Git hunk or visual selection |
| `<leader>gr` | Reset current Git hunk or visual selection |
| `<leader>gu` | Undo staged Git hunk |
| `<leader>gd` | Diff current file against the index |
| `]h` | Next Git hunk |
| `[h` | Previous Git hunk |

LazyGit must be installed on the system for these commands to work.

In LazyGit's files panel, select a file and press `e` to hide LazyGit and open
the working-tree file in the current Neovim session. Press `<leader>gg` to
return to LazyGit. Deleted files cannot be opened this way. This integration
only applies to LazyGit launched from Neovim.

## Save

| Key | Action |
| --- | --- |
| `Ctrl-s` | Save file |

Supported buffers are formatted automatically on save.

C and C++ formatting uses clang-format.

| Filetypes | Formatter |
| --- | --- |
| Lua | stylua |
| JavaScript, TypeScript, JSON, HTML, CSS, YAML | prettier |
| Shell | shfmt |
| C, C++ | clang-format |
| Python | ruff format |

Use `<leader>f` to format the current buffer manually.

## Copilot

Copilot suggestions appear inline, not inside the completion menu.

| Key | Action |
| --- | --- |
| `Tab` | Accept inline suggestion in insert mode |
| `Alt-]` / `Alt-[` | Next / previous inline suggestion |
| `Ctrl-]` | Dismiss inline suggestion |

Copilot uses the enterprise instance `https://siemens.ghe.com/` (`auth_provider_url` in `lua/plugins/completion.lua`), not `github.com`.

Authenticate once with:

```vim
:Copilot auth signin
```
