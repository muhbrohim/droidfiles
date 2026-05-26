# ~/.bashrc -- Termux bash config
# ===========================================================================
# Symlinked from $DROIDFILES/bash/.bashrc by install.sh.
# Edit the source in the repo, not the symlink target.
# ===========================================================================

# Bail out early for non-interactive shells.
case $- in *i*) ;; *) return ;; esac

# --- repo root --------------------------------------------------------------
# Where this dotfiles checkout lives. Override in ~/.bashrc.local if needed.
export DROIDFILES="${DROIDFILES:-$HOME/droidfiles}"

# --- environment ------------------------------------------------------------
export EDITOR='vim'
export VISUAL='vim'
export PAGER='less'
export LESS='-R -i -M --use-color'
export LANG="${LANG:-en_US.UTF-8}"

# Termux storage shortcut (after `termux-setup-storage`).
[ -d "$HOME/storage" ] && export STORAGE="$HOME/storage"

# Per-user binaries.
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
case ":$PATH:" in
    *":$HOME/bin:"*) ;;
    *) export PATH="$HOME/bin:$PATH" ;;
esac

# --- history ----------------------------------------------------------------
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoredups:erasedups:ignorespace
HISTTIMEFORMAT='%F %T  '
shopt -s histappend cmdhist

# Append (don't overwrite) on every prompt; share across sessions.
PROMPT_COMMAND='history -a; history -n; '"${PROMPT_COMMAND:-}"

# --- shell behavior ---------------------------------------------------------
shopt -s checkwinsize autocd cdspell dirspell globstar nocaseglob

# --- prompt -----------------------------------------------------------------
# Plain bash PS1: user@host cwd (branch) $   Colored when terminal supports it.
_droid_git_branch() {
    local b
    b=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || return
    printf ' (%s)' "$b"
}

if [ -t 1 ] && command -v tput >/dev/null 2>&1 && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
    _c_reset=$'\[\e[0m\]'
    _c_user=$'\[\e[1;32m\]'
    _c_path=$'\[\e[1;34m\]'
    _c_git=$'\[\e[0;33m\]'
    _c_err=$'\[\e[1;31m\]'
    PS1="${_c_user}\u@\h${_c_reset}:${_c_path}\w${_c_git}\$(_droid_git_branch)${_c_reset} \$([ \$? -ne 0 ] && printf '${_c_err}!${_c_reset}')\$ "
else
    PS1='\u@\h:\w$(_droid_git_branch) \$ '
fi

# --- aliases ----------------------------------------------------------------
# Intentionally NOT defined:
#   alias find=fd  / alias grep=rg   (shadowing risk; many scripts break)
alias v='vim'
alias vi='vim'
alias ll='ls -lh --color=auto'
alias la='ls -lha --color=auto'
alias l='ls --color=auto'
alias ls='ls --color=auto'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias gs='git status -s'

# Termux package manager shortcuts.
alias pku='pkg update && pkg upgrade'
alias pki='pkg install'
alias pkr='pkg uninstall'
alias pks='pkg search'
alias pkl='pkg list-installed'

# eza if installed (drop-in upgrade for ls).
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --color=auto'
    alias ll='eza -l --icons --sort=name'
    alias la='eza -la --icons --sort=name'
    alias lt='eza -l --icons --sort=modified'
fi

# bat if installed.
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never --style=plain'
fi

# Termux storage convenience.
cdstor() { cd "$HOME/storage/shared/${1:-}"; }

# --- helpers ----------------------------------------------------------------
# `mkcd <dir>` -- mkdir + cd.
mkcd() { [ -z "$1" ] && { echo "usage: mkcd <dir>"; return 1; }; mkdir -p -- "$1" && cd -- "$1"; }

# `extract <archive>` -- open whatever Termux usually hands you.
extract() {
    [ -f "$1" ] || { echo "extract: not a file: $1"; return 1; }
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf  "$1" ;;
        *.tar.gz|*.tgz)   tar xzf  "$1" ;;
        *.tar.xz|*.txz)   tar xJf  "$1" ;;
        *.tar)            tar xf   "$1" ;;
        *.bz2)            bunzip2  "$1" ;;
        *.gz)             gunzip   "$1" ;;
        *.xz)             unxz     "$1" ;;
        *.zip)            unzip    "$1" ;;
        *.7z)             7z x     "$1" ;;
        *.rar)            unrar x  "$1" ;;
        *) echo "extract: unsupported: $1"; return 1 ;;
    esac
}

# `bck <file>` -- create file.vN copy.
bck() {
    local file="$1"
    [ -z "$file" ] || [ ! -e "$file" ] && { echo "bck: file not found: $file" >&2; return 1; }
    local dir name ext base n=1 new
    dir=$(dirname -- "$file")
    base=$(basename -- "$file")
    name="${base%.*}"
    if [ "$base" = "$name" ]; then ext=""; else ext=".${base##*.}"; fi
    while :; do
        new="$dir/${name}.v${n}${ext}"
        [ ! -e "$new" ] && break
        n=$((n+1))
    done
    cp -- "$file" "$new" && echo "Backed up: $new"
}

# `pslist [pat]` / `pskill <pat>` -- process helpers.
pslist() {
    local pat="${1:-}"
    if [ -z "$pat" ]; then
        ps -eo pid,user,pcpu,pmem,comm,args --sort=-pcpu 2>/dev/null | head -n 30
    else
        ps -eo pid,user,pcpu,pmem,comm,args 2>/dev/null | grep -i -- "$pat" | grep -v grep
    fi
}
pskill() {
    local pat="${1:-}"
    [ -z "$pat" ] && { echo "usage: pskill <pattern>"; return 1; }
    local m; m=$(ps -eo pid,comm,args 2>/dev/null | grep -i -- "$pat" | grep -v grep)
    [ -z "$m" ] && { echo "pskill: no matches for '$pat'."; return 0; }
    echo "$m"
    printf 'kill the above? [y/N] '; local ans; read -r ans
    [ "$ans" = "y" ] || [ "$ans" = "Y" ] || { echo "Cancelled."; return 0; }
    echo "$m" | awk '{print $1}' | xargs -r kill -9
    echo "pskill: done."
}

# --- fuzzy helpers (require fzf + fd + rg + bat; skip cleanly if missing) ---
_require() { command -v "$1" >/dev/null 2>&1 || { echo "${2:-$1}: '$1' not found" >&2; return 1; }; }

# `cdf` -- pick a directory and cd into it.
cdf() {
    _require fd  cdf || return
    _require fzf cdf || return
    local d; d=$(fd --type d | fzf --prompt 'cd into: ')
    [ -n "$d" ] && cd -- "$d"
}

# `rgf [pattern]` -- ripgrep + fzf, open hit in vim.
rgf() {
    _require rg  rgf || return
    _require fzf rgf || return
    local k="$1"
    if [ -z "$k" ]; then printf 'Search: '; IFS= read -r k; fi
    [ -z "$k" ] && { echo Cancelled.; return; }
    local preview='cat'; command -v bat >/dev/null 2>&1 && preview='bat --style=numbers --color=always --line-range {2}: {1}'
    rg --no-heading --line-number --color=always -i -- "$k" . \
        | fzf --ansi --delimiter : --prompt "Search '$k': " \
            --preview "$preview" \
            --bind "enter:execute(vim {1} +{2})"
}

# `vf [pattern]` -- fd + fzf, open in vim.
vf() {
    _require fd  vf || return
    _require fzf vf || return
    local pattern="$1"
    if [ -z "$pattern" ]; then printf 'Search for file: '; IFS= read -r pattern; fi
    [ -z "$pattern" ] && { echo Cancelled.; return; }
    local preview='cat'; command -v bat >/dev/null 2>&1 && preview='bat --style=numbers --color=always {}'
    local file; file=$(fd --type f -i -- "$pattern" . | fzf --prompt 'Open file: ' --preview "$preview")
    [ -n "$file" ] && vim "$file"
}

# `y` -- yazi launcher (cd to its final cwd).
y() {
    _require yazi y || return
    local tmp; tmp=$(mktemp -t yazi-cwd.XXXXXX)
    yazi "$@" --cwd-file="$tmp"
    local cwd; cwd=$(<"$tmp")
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && cd -- "$cwd"
    rm -f -- "$tmp"
}

# --- gcp: safe one-command git sync ----------------------------------------
# Usage: gcp [-a] [-n] [message]
#   stage tracked -> commit -> pull --rebase --autostash -> push
gcp() {
    local message="" all=0 dry=0
    while [ $# -gt 0 ]; do
        case "$1" in
            -a|--all)     all=1; shift ;;
            -n|--dry-run) dry=1; shift ;;
            -h|--help)
                printf 'gcp [-a] [-n] [message]\n  -a stage untracked too\n  -n dry run\n'
                return 0 ;;
            *) message="$1"; shift ;;
        esac
    done
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "gcp: not a git repo." >&2; return 1; }

    local branch; branch=$(git rev-parse --abbrev-ref HEAD)
    local risky='(\.env(\..+)?|\.key|\.pem|\.pfx|\.p12|\.crt|(^|/)id_rsa(\..+)?|(^|/)secrets\..+|\.log)$'
    local max=$((5 * 1024 * 1024))

    local changed line p size blocked=0
    changed=()
    while IFS= read -r line; do
        p="${line:3}"
        [[ "$p" == *' -> '* ]] && p="${p##* -> }"
        p="${p%\"}"; p="${p#\"}"
        changed+=("$p")
    done < <(git status --porcelain=v1)

    for p in "${changed[@]}"; do
        if [[ "$p" =~ $risky ]]; then
            echo "  blocked: $p (matches risky pattern)" >&2; blocked=1
        fi
        if [ -f "$p" ]; then
            size=$(stat -c%s -- "$p" 2>/dev/null || stat -f%z -- "$p" 2>/dev/null)
            if [ -n "$size" ] && [ "$size" -gt "$max" ]; then
                echo "  blocked: $p (size $size B > 5 MB)" >&2; blocked=1
            fi
        fi
    done
    [ "$blocked" -eq 1 ] && { echo "gcp: blocked. Fix or use git directly." >&2; return 1; }

    local auto_msg tops=""
    if [ ${#changed[@]} -eq 0 ]; then
        auto_msg="sync: changes [$branch] $(date +%Y-%m-%d_%H-%M)"
    else
        tops=$(printf '%s\n' "${changed[@]}" | awk -F/ '{print $1}' | sort -u | paste -sd, -)
        auto_msg="sync: $tops [$branch] $(date +%Y-%m-%d_%H-%M)"
    fi
    local msg="${message:-$auto_msg}"

    if [ "$dry" -eq 1 ]; then
        echo "gcp dry-run on [$branch]"
        echo "  stage: $([ $all -eq 1 ] && echo 'git add -A' || echo 'git add -u')"
        echo "  msg  : $msg"
        printf '  file : %s\n' "${changed[@]:-(none)}"
        return 0
    fi

    if [ "$all" -eq 1 ]; then git add -A; else git add -u; fi || return $?
    if [ -n "$(git diff --cached --name-only)" ]; then
        git commit -m "$msg" || return $?
    else
        echo "gcp: nothing to commit."
    fi

    if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
        git pull --rebase --autostash || {
            echo "gcp: rebase stopped. Resolve, then: git rebase --continue && git push" >&2
            return 1
        }
    fi
    git push || return $?
    echo "gcp: pushed on [$branch]"
    git --no-pager log -1 --pretty=format:'  %h  %s' HEAD; echo
}

# --- tooling integrations ---------------------------------------------------
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
if command -v fzf >/dev/null 2>&1; then
    [ -f "$PREFIX/share/fzf/key-bindings.bash" ] && source "$PREFIX/share/fzf/key-bindings.bash"
    [ -f "$PREFIX/share/fzf/completion.bash"   ] && source "$PREFIX/share/fzf/completion.bash"
fi

# --- per-machine private overrides (not tracked) ---------------------------
[ -f "$HOME/.bashrc.local" ] && source "$HOME/.bashrc.local"
