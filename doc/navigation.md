# Navigation Guide

This setup has one navigation rule: use `cmd-h/j/k/l` (macOS) or `Super-h/j/k/l` (Omarchy) to move everywhere; `Ctrl-h/j/k/l` also works inside the terminal.

| Layer | Scope | Main keys |
| --- | --- | --- |
| AeroSpace | macOS windows and workspaces | `cmd-h/j/k/l`, `cmd-1..8` |
| tmux | Terminal sessions, windows, panes | `C-a`, `Ctrl-h/j/k/l` |
| Neovim | Buffers, splits, code | `<leader>`, `Ctrl-h/j/k/l` |

## Daily Mental Model

| Need | Use |
| --- | --- |
| Move between macOS apps/windows | AeroSpace |
| Move between terminal panes | tmux |
| Move between visible editor splits | Neovim |
| Move between open files | Neovim buffers |
| Open a shell without leaving Neovim | Floating terminal |

## Core Keys

| Key | Action |
| --- | --- |
| `cmd-h/j/k/l` | Move between AeroSpace windows |
| `Ctrl-h/j/k/l` | Move between Neovim splits and tmux panes |
| `Tab` | Next Neovim buffer |
| `Shift-Tab` | Previous Neovim buffer |
| `<leader><leader>` | Search open buffers |
| `<leader>e` | Toggle file explorer |
| `I` in Neo-tree | Open a file for inspection without keeping it as a buffer |
| `<leader>tt` | Toggle floating terminal |

## One Key Across Machines

`Super-h/j/k/l` on Omarchy and `cmd-h/j/k/l` on macOS move through Neovim splits, tmux panes, then windows of the machine in front of you, locally and over SSH.

1. tmux (and Neovim outside tmux) marks the window title with `[nav]`.
2. The window manager sends `Ctrl-h/j/k/l` to a marked terminal and moves window focus otherwise. Omarchy uses `omarchy/navigation.lua`; AeroSpace uses `scripts/aerospace-nav.sh` (Ghostty 1.3+ AppleScript).
3. At an edge, `scripts/nav.sh` moves window focus. Over SSH it calls back the client machine.

Requirements for SSH: this repository on both machines, and key-based SSH in both directions with the `mac` and `tour` aliases (see `HOSTS` in `scripts/nav.sh`). Clients without a matching alias keep tmux wrap-around. Start `ssh` directly from Ghostty; nested tmux is not supported.

If a terminal program blocks the keys, use `Super-arrows` on Omarchy or the mouse on macOS.

## Recommended Workflow

1. Open Ghostty.
2. Start or attach a tmux session.
3. Open a project in Neovim inside tmux.
4. Use AeroSpace for macOS windows.
5. Use tmux for terminal panes.
6. Use Neovim for files, buffers, splits, and code navigation.
