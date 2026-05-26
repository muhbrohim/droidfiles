# vim

Plain vim config for Termux. **No plugin manager. No external dependencies.**
Works with the tiny vim build that `pkg install vim` may give you.

Symlinked to `~/.vimrc`.

## Key mappings (leader = Space)

| Mapping       | Action                          |
| ------------- | ------------------------------- |
| `jk` (insert) | Esc                             |
| `<leader>w`   | `:w`                            |
| `<leader>q`   | `:q`                            |
| `<leader>x`   | `:x`                            |
| `<leader>e`   | netrw file explorer             |
| `<leader><space>` | clear search highlight      |
| `<S-h>` / `<S-l>` | previous / next buffer      |
| `<leader>bd`  | delete buffer                   |
| `<C-h/j/k/l>` | move between splits             |
| `<leader>v` / `<leader>s` | vsplit / split      |
| `<A-j>` / `<A-k>` | move line down / up         |
| `<leader>y/p/P` | yank/paste via `+` register   |
| `<leader>D/u` | half-page down / up             |
| `<` / `>` (visual) | indent and stay in visual  |

## Privacy / per-machine overrides

`.vimrc` sources `~/.vimrc.local` if it exists. Drop machine-specific
or work-specific settings there; it's gitignored.
