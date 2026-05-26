#!/data/data/com.termux/files/usr/bin/env bash
# ============================================================================
# uninstall.sh -- remove the symlinks created by install.sh.
# Dry run by default. Pass --apply to remove. Pass --pkgs to also `pkg
# uninstall` everything in pkglist.txt.
# ============================================================================
set -uo pipefail

DOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./symlinks.sh
source "$DOT_DIR/symlinks.sh"

APPLY=0
PKGS=0
for arg in "$@"; do
    case "$arg" in
        --apply) APPLY=1 ;;
        --pkgs)  PKGS=1 ;;
        -h|--help)
            cat <<EOF
usage: $(basename "$0") [--apply] [--pkgs]
  --apply  actually remove (default is dry run)
  --pkgs   also remove packages listed in pkglist.txt
EOF
            exit 0 ;;
        *) echo "unknown arg: $arg" >&2; exit 1 ;;
    esac
done

[ "$APPLY" -eq 0 ] && echo ">>> Dry run. Re-run with --apply to actually remove."

removed=0
skipped=0
while IFS='|' read -r src tgt label; do
    [ -z "${src:-}" ] && continue
    case "$src" in '#'*) continue;; esac
    if [ ! -e "$tgt" ] && [ ! -L "$tgt" ]; then
        printf '    [absent]      %s: %s\n' "$label" "$tgt"
        continue
    fi
    if [ ! -L "$tgt" ]; then
        printf '\033[1;33m    [not-symlink] %s: %s (skipping)\033[0m\n' "$label" "$tgt"
        skipped=$((skipped+1))
        continue
    fi
    if [ "$APPLY" -eq 1 ]; then
        rm -f -- "$tgt" && printf '\033[1;32m    [removed]      %s: %s\033[0m\n' "$label" "$tgt"
    else
        printf '\033[1;36m    [would-remove] %s: %s\033[0m\n' "$label" "$tgt"
    fi
    removed=$((removed+1))
done < <(_droidfiles_symlinks "$DOT_DIR" | grep -Ev '^\s*(#|$)')

echo
if [ "$APPLY" -eq 1 ]; then
    printf '\033[1;32m>>> Removed %d symlink(s), skipped %d non-symlink target(s).\033[0m\n' \
        "$removed" "$skipped"
else
    printf '\033[1;33m>>> Would remove %d symlink(s), would skip %d non-symlink target(s).\033[0m\n' \
        "$removed" "$skipped"
fi

if [ "$PKGS" -eq 1 ]; then
    echo
    echo ">>> Removing packages from pkglist.txt"
    mapfile -t _pkgs < <(grep -Ev '^\s*(#|$)' "$DOT_DIR/pkglist.txt")
    if [ "$APPLY" -eq 1 ]; then
        [ ${#_pkgs[@]} -gt 0 ] && pkg uninstall -y "${_pkgs[@]}" || true
    else
        printf '    [would-remove pkg] %s\n' "${_pkgs[@]}"
    fi
fi

echo
echo ">>> Done."
