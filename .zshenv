# .zshenv is always sourced: interactive, non-interactive, login, and agent shells.

# zemlekop: users-managed

export PATH=$HOME/.local/bin:$HOME/bin:$PATH

export EDITOR=nvim

set -a

if [[ -f $HOME/.cargo/env ]]; then
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
fi

if [[ -f $HOME/.env ]]; then
    source "$HOME/.env"
fi

if [[ -f $HOME/.local/.env ]]; then
    # shellcheck disable=SC1091
    source "$HOME/.local/.env"
fi

if [[ -f $HOME/.local/env ]]; then
    # shellcheck disable=SC1091
    source "$HOME/.local/env"
fi

set +a


path+=(
    /usr/local/sbin
    /usr/sbin
    /sbin
)


if [[ $OSTYPE == darwin* && -d $HOME/.orbstack ]]; then
    export DOCKER_HOST=unix://$HOME/.orbstack/run/docker.sock
fi


# brew

# Ubuntu's /etc/zsh/zshrc runs a bare compinit, which asks about Linuxbrew
# files owned by the brew user. Oh My Zsh runs compinit itself.
# shellcheck disable=SC2034
skip_global_compinit=1

brew_path=

case $OSTYPE in
    darwin*) brew_path=/opt/homebrew ;;
    linux*)  brew_path=/home/linuxbrew/.linuxbrew ;;
esac

if [[ -e $brew_path/bin/brew ]]; then
    eval "$("$brew_path/bin/brew" shellenv)"
fi

if [[ -n $HOMEBREW_PREFIX ]]; then
    if [[ $OSTYPE == darwin* ]]; then

    # brew info --installed --json=v1 | jq -r '
    #   .[] | select(
    #     .keg_only == false and
    #     (.caveats != null and (.caveats | contains("gnubin") or contains("libexec")))
    #   ) | .name'

        brew_shadow_prefixes=(
            coreutils
            findutils
            gnu-sed
            gnu-tar
            gnu-which
            gpatch
            grep
            libtool
            make
        )

        # brew info --installed --json=v1 | jq -r '.[] | select(.keg_only == true) | "\(.name): \(.keg_only_reason.reason)"'
        # brew info --installed --json=v1 | jq -r '.[] | select(.keg_only == true and .keg_only_reason.reason == ":provided_by_macos") | .name'
        brew_keg_only=(
            curl
            libarchive
            m4
            ncurses
            sqlite
            unzip
            zip
            zlib
            ffmpeg-full
            imagemagick-full
            rustup
        )

        for pkg in $brew_shadow_prefixes; do
            path=("$HOMEBREW_PREFIX/opt/$pkg/libexec/gnubin" $path)
        done

        for pkg in $brew_keg_only; do
            path=("$HOMEBREW_PREFIX/opt/$pkg/bin" $path)
        done

    elif [[ $OSTYPE == linux* ]]; then
        brew_keg_only=(
            rustup
        )

        for pkg in $brew_keg_only; do
            path=("$HOMEBREW_PREFIX/opt/$pkg/bin" $path)
        done
    fi

    unset brew_path brew_shadow_prefixes brew_keg_only
fi



# rust

# shellcheck disable=SC1091
if [[ -f ${CARGO_HOME:-$HOME/.cargo}/env ]]; then
    source "${CARGO_HOME:-$HOME/.cargo}/env"
fi


# Node.js

export FNM_DIR=${FNM_DIR:-$HOME/.local/share/fnm}

if [[ -d $FNM_DIR/aliases/default/bin ]]; then
    export PATH=$FNM_DIR/aliases/default/bin:$PATH
fi


# pnpm

export PNPM_HOME=$HOME/Library/pnpm
export PATH=$PNPM_HOME/bin:$PATH


# bun

if [[ -d $HOME/.bun ]]; then
    export BUN_INSTALL=$HOME/.bun
    export PATH=$BUN_INSTALL/bin:$PATH
fi


# orbstack

# shellcheck disable=SC1091
export PATH=$HOME/.orbstack/bin:$PATH


# acme.sh

# shellcheck disable=SC1091
if [[ -f $HOME/.acme.sh/acme.sh.env ]]; then
    source "$HOME/.acme.sh/acme.sh.env"
fi


# Android SDK

export ANDROID_HOME=$HOME/Library/Android/sdk
export SDKMAN_DIR=$HOME/.sdkman

export PATH=$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin


# gcloud

# shellcheck disable=SC1091
if [[ -f $HOME/.google-cloud-sdk/path.zsh.inc ]]; then
    source "$HOME/.google-cloud-sdk/path.zsh.inc"
fi


# openclaw

export PATH=$HOME/.openclaw/bin:$PATH


# claude code cli

export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
export CLAUDE_CODE_DISABLE_TELEMETRY=1
export CLAUDE_CODE_DISABLE_ERROR_REPORTING=1

export CLAUDE_CODE_EVEN_MORE_DANGEROUSLY_SKIP_PERMISSIONS=1
export CLAUDE_CODE_DISABLE_MOUNTED_DRIVE_RM_PROMPT=1
export CLAUDE_CODE_DISABLE_SUBSTITUTION_RM_PROMPT=1
export CLAUDE_CODE_DISABLE_INLINE_SHELL_RM_PROMPT=1
export CLAUDE_CODE_DISABLE_DANGEROUS_RM_TIMEOUT=1

export CLAUDE_CODE_DISABLE_ARTIFACT=1
export CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY=1


export LLM_HTTP_PROXY=http://192.168.5.4:55440
export LLM_HTTPS_PROXY="$LLM_HTTP_PROXY"
export LLM_NO_PROXY=localhost,127.0.0.1/8,192.168.0.0/16

# there must not be default values

unset HTTPS_PROXY
unset HTTP_PROXY
unset NO_PROXY


# =============================================================================
# Project environment
# =============================================================================

autoload -Uz add-zsh-hook

typeset -ga ZSH_PROJECT_ROOTS=(
    "$HOME/GitHub"
    "$HOME/Documents/Projects"
    "$HOME/projects"
    "/Volumes/T7/Projects"
)

function zsh_project_env() {
    local root dir venv_name
    local target_venv=
    local target_bin=

    venv_name=${UV_PROJECT_ENVIRONMENT:-.venv}

    for root in $ZSH_PROJECT_ROOTS; do
        [[ $PWD == $root/* ]] || continue

        dir=$PWD

        while [[ $dir != $root ]]; do
            [[ -z $target_venv && -f $dir/$venv_name/bin/activate ]] \
                && target_venv=$dir/$venv_name

            [[ -z $target_bin && -d $dir/node_modules/.bin ]] \
                && target_bin=$dir/node_modules/.bin

            [[ -n $target_venv && -n $target_bin ]] \
                && break

            dir=${dir:h}
        done

        break
    done

    [[ -n $ZSH_PROJECT_BIN && $ZSH_PROJECT_BIN != $target_bin ]] \
        && path=(${path:#$ZSH_PROJECT_BIN})

    typeset -g ZSH_PROJECT_BIN=$target_bin

    [[ -n $target_bin && ${path[(Ie)$target_bin]} -eq 0 ]] \
        && path=($target_bin $path)

    return 0
}

zsh_project_env
add-zsh-hook chpwd zsh_project_env


# =============================================================================
# PATH sorter
# =============================================================================

function zsh_sort_path() {
    # -g because a function-local `path` would shadow the global one and empty PATH
    typeset -gaU path
    local -a priority new_path current_path matches
    local pat
    current_path=($path)

    priority=(
        "${VIRTUAL_ENV:-/nonexistent}/bin"
        "${ZSH_PROJECT_BIN:-/nonexistent}"
        "$PWD/.*/**"
        "$PWD/**"
    )

    priority+=(
        "$HOME/.local/bin"
        "$HOME/.*/**"
        "$HOME/**"
    )

    if [[ -n $HOMEBREW_PREFIX ]]; then
        priority+=(
            "$HOMEBREW_PREFIX/opt/**/gnubin"
            "$HOMEBREW_PREFIX/opt/**/libexec/**"
            "$HOMEBREW_PREFIX/opt/**"
            "$HOMEBREW_PREFIX/**/gnubin"
            "$HOMEBREW_PREFIX/**/libexec/**"
            "$HOMEBREW_PREFIX/**/sbin"
            "$HOMEBREW_PREFIX/**/bin"
            "$HOMEBREW_PREFIX/**"
        )
    fi

    case $OSTYPE in
        darwin*) priority+=("/Applications/**"
                            "/Library/**"
                            "/System/**") ;;
        linux*)  priority+=("/snap/**"
                            "/opt/**"
                            "/usr/local/sbin"
                            "/usr/local/bin"
                            "/usr/local/**") ;;
    esac

    priority+=("/**/sbin" "/**/bin")

    for pat in $priority; do
        # shellcheck disable=SC2296
        matches=(${(M)current_path:#$~pat})
        new_path+=($matches)
        current_path=(${current_path:|matches})
    done

    new_path+=($current_path)
    # shellcheck disable=SC1036
    path=("$HOME/.local/bin-overrides" $^new_path(N-/))
}

zsh_sort_path
