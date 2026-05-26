# bash

Bash config for Termux.

Symlinked to `~/.bashrc`.

## Highlights

- Plain PS1 with git branch + last-exit-code marker (no external prompt deps).
- History: 10k entries, dedup, shared across sessions.
- `EDITOR=vim`, `PAGER=less`.
- Termux `pkg` aliases: `pku/pki/pkr/pks/pkl`.
- Helpers: `mkcd`, `extract`, `bck`, `pslist`, `pskill`, `cdf`, `rgf`, `vf`,
  `y` (yazi), `gcp` (safe git sync), `cdstor` (jump to `~/storage/shared`).
- Auto-upgrades `ls` to `eza` and `cat` to `bat` when those are installed.
- Integrates `zoxide` and `fzf` key bindings if available.

## Intentionally NOT aliased

- `find` to `fd` -- shadows GNU `find`; breaks many scripts.
- `grep` to `rg` -- different default semantics.

Use the real names.

## Private overrides

`.bashrc` sources `~/.bashrc.local` if it exists. The `.gitignore`
matches `**/*.local`, so anything in that file stays out of the repo.
