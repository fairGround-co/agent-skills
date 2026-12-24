#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob dotglob

case $(uname -s) in
    MINGW*|MSYS*|CYGWIN*)
        echo 'Use install.ps1 on Windows to create live directory junctions.' >&2
        exit 1 ;;
esac

force=false
if [[ $# == 1 && $1 == --force ]]; then
    force=true
elif [[ $# != 0 ]]; then
    echo "Usage: bash install.sh [--force]" >&2
    exit 2
fi

[[ ${HOME:-} == /* && -d $HOME && $HOME != / ]] || { echo 'Invalid HOME' >&2; exit 1; }
HOME=$(cd -P -- "$HOME" && pwd -P)
[[ $HOME != / ]] || { echo 'Invalid HOME' >&2; exit 1; }
root=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
profiles=(.claude .codex .gemini/config)
if [[ -d $HOME/.claude-clean ]]; then profiles+=(.claude-clean); fi

is_copy() {
    local path=$1 source=$2
    [[ -d $path && ! -L $path && -r $path && -x $path ]] || return 1
    local entries=("$path"/*)
    [[ ${#entries[@]} == 1 && -f $path/SKILL.md && ! -L $path/SKILL.md ]] &&
        cmp -s "$source/SKILL.md" "$path/SKILL.md"
}

for profile in "${profiles[@]}"; do
    parent=$HOME
    IFS=/ read -r -a parts <<< "$profile/skills"
    for part in "${parts[@]}"; do
        parent=$parent/$part
        if [[ -L $parent || ( -e $parent && ! -d $parent ) ]]; then
            echo "Skipping conflicting parent $parent" >&2
            continue 2
        fi
        if [[ ! -d $parent ]]; then mkdir "$parent"; fi
    done

    for source in "$root"/*; do
        [[ ! -L $source && -d $source && -f $source/SKILL.md && ! -L $source/SKILL.md ]] || continue
        dest=$parent/${source##*/}
        backup=
        if [[ -L $dest || -e $dest ]]; then
            if [[ -L $dest && $dest -ef $source ]]; then continue; fi
            if [[ $source -ef $dest || $source == "$dest/"* ]]; then
                echo "Skipping checkout at $dest" >&2
                continue
            fi
            if ! $force && ! is_copy "$dest" "$source"; then
                echo "Skipping local content at $dest" >&2
                continue
            fi
            backup=$(mktemp -d "$HOME/.agent-skills-backup.XXXXXXXX")/${source##*/}
            echo "Saving $dest to $backup"
            mv "$dest" "$backup"
        fi
        # Only link into a vacant path. Never unlink a conflicting entry.
        if ! ln -sn "$source" "$dest"; then
            if [[ -n $backup && ! -e $dest && ! -L $dest ]]; then mv "$backup" "$dest"; fi
            exit 1
        fi
        echo "Linked $dest"
    done
done
