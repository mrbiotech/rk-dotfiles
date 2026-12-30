# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#
# Executes commands at the start of an interactive session.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

export TERM="xterm-256color"
export COLORTERM="truecolor"

# Source Prezto.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# http://jeroenjanssens.com/2013/08/16/quickly-navigate-your-filesystem-from-the-command-line.html
# http://jeroenjanssens.com/2013/08/16/quickly-navigate-your-filesystem-from-the-command-line.html
export MARKPATH=$HOME/.marks

# Mark name -> variable name: windls -> WINDLS, my-proj -> MY_PROJ, 2024 -> _2024
function _markvar {
    local var
    var=$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]' | tr -c 'A-Z0-9_' '_')
    case $var in [0-9]*) var="_$var" ;; esac
    printf '%s' "$var"
}
# Export a mark's variable, unless that name already holds something else
function _exportmark {
    local var target current
    var=$(_markvar "$1")
    target=$(readlink "$MARKPATH/$1") || return 1
    eval "current=\${$var-}"
    if [ -n "$current" ] && [ "$current" != "$target" ]; then
        return 1
    fi
    export "$var=$target"
}
function jump {
    cd -P "$MARKPATH/$1" 2>/dev/null || echo "No such mark: $1"
}
function mark {
    local name="${1:-$(basename "$PWD")}"
    if [ -L "$MARKPATH/$name" ]; then
        echo "Mark already exists: $name (unmark it first)"
        return 1
    fi
    mkdir -p "$MARKPATH" && ln -s "$(pwd)" "$MARKPATH/$name" || return 1
    _exportmark "$name" || echo "Marked, but \$$(_markvar "$name") is already in use, so it was left alone"
}
function unmark {
    local var target current
    if [ ! -L "$MARKPATH/$1" ]; then
        echo "No such mark: $1"
        return 1
    fi
    var=$(_markvar "$1")
    target=$(readlink "$MARKPATH/$1")
    rm -i "$MARKPATH/$1"
    # Only unset if the mark is really gone and the variable is ours
    eval "current=\${$var-}"
    if [ ! -L "$MARKPATH/$1" ] && [ "$current" = "$target" ]; then
        unset "$var"
    fi
}
function marks {
    \ls -l "$MARKPATH" | tail -n +2 | sed 's/  / /g' | cut -d' ' -f9- | awk -F ' -> ' '{printf "%-10s -> %s\n", $1, $2}'
}

# Recreate the variables for existing marks in each new shell
while IFS= read -r _mark; do
    _exportmark "$_mark"
done < <(command ls -1 "$MARKPATH" 2>/dev/null)
unset _mark

# Tab completion
if [ -n "$ZSH_VERSION" ]; then
    function _completemarks {
        reply=($(command ls "$MARKPATH"))
    }
    compctl -K _completemarks jump
    compctl -K _completemarks unmark
elif [ -n "$BASH_VERSION" ]; then
    function _completemarks {
        COMPREPLY=($(compgen -W "$(command ls "$MARKPATH")" -- "${COMP_WORDS[COMP_CWORD]}"))
    }
    complete -F _completemarks jump unmark
fi

fpath=(~/.zsh/completions $fpath)
autoload -Uz compinit

dls () {
  # directory LS
  echo `ls -l | grep "^d" | awk '{ print $9 }' | tr -d "/"`
}

source "$HOME/.aliases.sh"
# eval "$(starship init zsh)"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# bun completions
[ -s "/home/richk/.bun/_bun" ] && source "/home/richk/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
