#!/data/data/com.termux/files/usr/bin/env bash
# ============================================================================
# install.sh -- bootstrap droidfiles on Termux (Android).
#
# Idempotent. No sudo. No services. Just packages + two symlinks.
# ============================================================================
set -uo pipefail

DOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./symlinks.sh
source "$DOT_DIR/symlinks.sh"

say()  { printf '\033[1;36m>>>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m    %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!!! %s\033[0m\n' "$*" >&2; }
err()  { printf '\033[1;31mERR %s\033[0m\n' "$*" >&2; }

# -- 0. sanity ---------------------------------------------------------------
say "Sanity checks"
if [ "${PREFIX:-}" != "/data/data/com.termux/files/usr" ]; then
    warn "PREFIX is '${PREFIX:-unset}'. This script targets Termux."
    printf "Continue anyway? [y/N] "; read -r _ans
    [ "$_ans" = "y" ] || [ "$_ans" = "Y" ] || exit 1
fi
ok "Termux environment OK"

# -- 1. update + upgrade -----------------------------------------------------
say "pkg update && pkg upgrade"
yes | pkg update  >/dev/null 2>&1 || warn "pkg update had a non-zero exit"
yes | pkg upgrade -y                || warn "pkg upgrade had a non-zero exit"

# -- 2. install packages -----------------------------------------------------
say "Installing packages from pkglist.txt"
mapfile -t _pkgs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/pkglist.txt")
if [ ${#_pkgs[@]} -gt 0 ]; then
    pkg install -y "${_pkgs[@]}" || warn "some packages failed (re-run after a pkg update)"
fi

# -- 3. termux-setup-storage (optional) --------------------------------------
if [ ! -d "$HOME/storage" ]; then
    printf "Run termux-setup-storage to mount ~/storage? [y/N] "
    read -r _ans
    if [ "$_ans" = "y" ] || [ "$_ans" = "Y" ]; then
        termux-setup-storage || warn "termux-setup-storage failed"
    fi
fi

# -- 4. symlinks -------------------------------------------------------------
say "Creating symlinks"
while IFS='|' read -r src tgt label; do
    [ -z "${src:-}" ] && continue
    case "$src" in '#'*) continue;; esac
    if [ ! -e "$src" ]; then
        warn "skip $label: source missing ($src)"
        continue
    fi
    mkdir -p "$(dirname "$tgt")"
    if [ -L "$tgt" ] || [ -e "$tgt" ]; then
        rm -rf "$tgt"
    fi
    ln -snf "$src" "$tgt" && ok "linked $label -> $tgt" || warn "link failed for $label"
done < <(_droidfiles_symlinks "$DOT_DIR" | grep -Ev '^\s*(#|$)')

# -- 5. smoke tests ----------------------------------------------------------
say "Smoke tests"
for tool in bash vim git curl fzf rg fd bat zoxide eza; do
    if command -v "$tool" >/dev/null 2>&1; then
        ok "$tool OK"
    else
        warn "$tool MISSING"
    fi
done

# -- 6. installed-packages snapshot -----------------------------------------
say "Snapshotting installed packages to pkglist.installed.txt"
pkg list-installed 2>/dev/null | awk -F/ 'NR>1 {print $1}' | sort -u \
    > "$DOT_DIR/pkglist.installed.txt" \
    && ok "wrote $DOT_DIR/pkglist.installed.txt"

# -- 7. post-install notes ---------------------------------------------------
cat <<'EOF'

>>> droidfiles bootstrap complete.

Next steps:

  1. Restart Termux, or run:  exec bash -l   to load the new .bashrc.

  2. Set git identity:
       git config --global user.email "you@example.com"
       git config --global user.name  "Your Name"

  3. Optional: enable OpenSSH server (port 8022) to edit from a desktop:
       pkg install openssh
       passwd                  # set a password
       sshd                    # start the daemon

  4. For private aliases / overrides, drop them in:
       ~/.bashrc.local         (gitignored)
       ~/.vimrc.local          (gitignored)

EOF
