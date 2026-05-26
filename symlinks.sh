#!/data/data/com.termux/files/usr/bin/env bash
# ============================================================================
# symlinks.sh -- shared symlink table sourced by install.sh and uninstall.sh.
# Format: SOURCE|TARGET|LABEL  (lines with # and blanks ignored)
# ============================================================================

_droidfiles_symlinks() {
    local D="$1"   # repo root
    cat <<EOF
$D/bash/.bashrc|$HOME/.bashrc|bashrc
$D/vim/.vimrc|$HOME/.vimrc|vimrc
EOF
}
