# shellcheck disable=SC2034,SC2168,SC2128,SC2206

# zemlekop: users-managed

# .zshrc is sourced by interactive shells only.
#
# Environment variables and PATH live in .zshenv, so that non-interactive
# shells, including the ones agents create, get the same environment. Keep only
# interactive configuration here: Oh My Zsh, themes, aliases, completions,
# keybindings, and shell functions.

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="eastwood"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="dd.mm.yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
    sudo ssh
    brew
    docker docker-compose
    git gh
    procs
    rsync rclone
    uv
    fnm npm
    fzf zoxide eza
)

case $OSTYPE in
    darwin*) plugins+=(macos sublime sublime-merge) ;;
    linux*)
        plugins+=(systemd)

        # Linuxbrew files belong to the brew user; compaudit would reject them.
        ZSH_DISABLE_COMPFIX=true

        if [[ -f /etc/lsb-release ]]; then
            linux_distrib=$(cat /etc/lsb-release | grep DISTRIB_ID | cut -d= -f2)

            case $linux_distrib in
                *Ubuntu*) plugins+=(ubuntu snap ufw) ;;
                *Debian*) plugins+=(debian) ;;
            esac
        fi
        ;;
esac

zstyle ':omz:plugins:eza' 'dirs-first' yes
zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'header' yes
zstyle ':omz:plugins:eza' 'icons' no
zstyle ':omz:plugins:eza' 'color-scale' size

# shellcheck disable=SC1091
source "$ZSH/oh-my-zsh.sh"

# Keep stt available for speech-to-text instead of the Sublime Text alias.
if [[ $OSTYPE == darwin* && ${aliases[stt]-} == 'subl .' ]]; then
    unalias stt
fi

# User configuration

if (( YAZI_LEVEL > 0 )); then
    PROMPT="[yazi]$PROMPT"
fi

if [[ $HOST == lima-* ]]; then
    PROMPT="[vm]$PROMPT"
    parse_git_dirty() { :; }

elif [[ -n $SSH_CONNECTION ]]; then
    PROMPT="[ssh]$PROMPT"


elif [[ $OSTYPE == darwin* ]]; then
    PROMPT="[mac]$PROMPT"

fi

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.

alias git-rm-ignored='git ls-files -i -c -X .gitignore -z | xargs -r0 git rm --cached --'
alias gg="git add '*'; git commit -m commit; git pull && git push"
alias sshl='ssh -L localhost:8000:localhost:8000 -L localhost:8080:localhost:8080'
alias sshl1='ssh -L localhost:8000:localhost:8001 -L localhost:8080:localhost:8081'
alias a=eza
alias diskmon='while true; do clear; duf -only local; sleep 10; done'

# =============================================================================

# fnm, Node.js

NODE_VERSION=24

command -v fnm &>/dev/null \
    && eval "$(fnm env --shell zsh)" \
    && fnm use "$NODE_VERSION" &>/dev/null \
    || true


# Ghostty

if [[ $TERM_PROGRAM == ghostty || $TERM == xterm-ghostty ]]; then
    if command -v mc &>/dev/null; then
        alias mc="TERM=xterm-256color mc"
    fi

    alias ssh="TERM=xterm-256color ssh"
fi


# yazi

# https://yazi-rs.github.io/docs/quick-start

if command -v yazi &>/dev/null; then
    function y() {
    	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    	command yazi "$@" --cwd-file="$tmp"
    	IFS= read -r -d '' cwd < "$tmp"
    	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    	command rm -f -- "$tmp"
    }
fi


# SDKMAN

# shellcheck disable=SC1091
if [[ -s $SDKMAN_DIR/bin/sdkman-init.sh ]]; then
    source "$SDKMAN_DIR/bin/sdkman-init.sh"
fi


# gcloud

# shellcheck disable=SC1091
if [[ -f $HOME/.google-cloud-sdk/completion.zsh.inc ]]; then
    source "$HOME/.google-cloud-sdk/completion.zsh.inc"
fi


# direnv

if command -v direnv &>/dev/null; then
    eval "$(direnv hook zsh)"
fi


# openclaw

# shellcheck disable=SC1091
if [[ -f $HOME/.openclaw/completions/openclaw.zsh ]]; then
    source "$HOME/.openclaw/completions/openclaw.zsh"
fi


# orbstack

# shellcheck disable=SC1091
if [[ -f $HOME/.orbstack/shell/init.zsh ]]; then
    source "$HOME/.orbstack/shell/init.zsh"
fi


# just

if command -v just &>/dev/null; then
    export JUST_COMPLETE_ALIASES=true

    # shellcheck disable=SC1090
    source <(JUST_COMPLETE=zsh just)

    function _just_clean() {
        local cur="${words[CURRENT]}"

        if [[ $cur == -* || $cur == */* ]]; then
            _clap_dynamic_completer_just "$@"
            return
        fi

        local _CLAP_COMPLETE_INDEX=$(( CURRENT - 1 ))
        local _CLAP_IFS=$'\n'
        local -a raw=("${(@f)$(
            _CLAP_IFS="$_CLAP_IFS" \
            _CLAP_COMPLETE_INDEX="$_CLAP_COMPLETE_INDEX" \
            JUST_COMPLETE="zsh" \
            just -- "${words[@]}" 2>/dev/null
        )}")

        local -a names=(${=$(just --summary 2>/dev/null)})
        if [[ ${JUST_COMPLETE_ALIASES:-} == true ]] && command -v jq &>/dev/null; then
            names+=(${(@f)$(just --dump --dump-format json 2>/dev/null | jq -r '.aliases | keys[]' 2>/dev/null)})
        fi

        local -A allowed=()
        local n
        for n in "${names[@]}"; do allowed[$n]=1; done

        local -a recipes=()
        local item key
        for item in "${raw[@]}"; do
            key="${item%%:*}"
            [[ -n ${allowed[$key]:-} ]] && recipes+=("$item")
        done

        if (( ${#recipes} )); then
            _describe -V 'recipes' recipes
        else
            _clap_dynamic_completer_just "$@"
        fi
    }

    compdef _just_clean just
fi


# brew & root

if [[ $OSTYPE == linux* ]] \
        && command -v brew &>/dev/null \
        && [[ $(id -u) == 0 ]]; then
    unalias brew &>/dev/null || true

    function brew() {
        if ! id brew &>/dev/null; then
            useradd -m brew
            chown -R brew "$HOMEBREW_PREFIX"
        fi

        (
            # runuser -u brew -- test -r . || cd /
            cd /
            runuser -u brew -- "$HOMEBREW_PREFIX/bin/brew" "$@"
        )
    }
fi


# claude

function claude() {
    HTTP_PROXY=http://192.168.5.4:55440 \
        HTTPS_PROXY=http://192.168.5.4:55440 \
        NO_PROXY=localhost,127.0.0.1/8,192.168.0.0/16 \
        command claude \
            --allow-dangerously-skip-permissions \
            --permission-mode bypassPermissions \
            --settings '{"sandbox":{"enabled":false}}'"${args[@]}"
}


# codex

function codex() {
    local arg
    local args=()
    local args_extra=(--yolo --no-daemon)

    for arg in "$@"; do
        if (( ${args_extra[(Ie)$arg]} == 0 )); then
            args+=("$arg")
        fi
    done

    HTTP_PROXY=http://192.168.5.4:55440 \
        HTTPS_PROXY=http://192.168.5.4:55440 \
        NO_PROXY=localhost,127.0.0.1/8,192.168.0.0/16 \
        command codex "${args_extra[@]}" "${args[@]}"
}


# agy

function agy() {
    local arg args=()

    for arg in "$@"; do
        if [[ $arg == --yolo ]]; then
            args+=(
                --dangerously-skip-permissions
                --mode=accept-edits
            )
        else
            args+=("$arg")
        fi
    done

    HTTPS_PROXY=http://192.168.5.4:55440 \
        HTTP_PROXY=http://192.168.5.4:55440 \
        NO_PROXY=localhost,127.0.0.1/8,192.168.0.0/16 \
        command agy "${args[@]}"
}


# macos ssh stuff

function unlock-keychain() {
    /usr/bin/security unlock-keychain "$HOME/Library/Keychains/login.keychain-db"
}


# shellcheck disable=SC1091

if [[ -e "$HOME/Documents/GitHub/zemlekop/herdr/restore/herdr-restore.zsh" ]]; then
    source "$HOME/Documents/GitHub/zemlekop/herdr/restore/herdr-restore.zsh"
fi


# =============================================================================
# Hints
# =============================================================================

unalias du df ls grep find &>/dev/null || true

function du() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `dust` or `ncdu` instead of `du`' >&2
    fi

    command du "$@"
}

function df() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `duf` instead of `df`' >&2
    fi

    command df "$@"
}

function ls() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `eza` instead of `ls`' >&2
    fi

    command ls "$@"
}

function grep() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `rg` instead of `grep`' >&2
    fi

    command grep "$@"
}

function find() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `fd` instead of `find`' >&2
    fi

    command find "$@"
}

function cat() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `bat` instead of `cat`' >&2
    fi

    command cat "$@"
}

function ps() {
    if [[ -t 1 ]]; then
        echo 'Hint: use `procs` instead of `ps`' >&2
    fi

    command ps "$@"
}

function remind() {
    echo "ls -lah"
    echo "curl -fsSL"
    echo "ps aux"
    echo "ss -ntlp"
    echo "journalctl -u nginx -f"
}


# =============================================================================
# PATH sorter
# =============================================================================

(( $+functions[zsh_sort_path] )) \
    && zsh_sort_path


# THIS LINE MUST BE THE LAST IN THE FILE


# Added by Antigravity CLI installer
export PATH="/Users/alexandergordeev/.local/bin:$PATH"
