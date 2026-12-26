#!/usr/bin/env bash
set -euo pipefail
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/test home"
repo="$sandbox/test repo"
mkdir -p "$HOME" "$repo"/{alpha,beta,ignored,templates/nested}
cp "$(dirname "$0")/../install.sh" "$repo"
echo one > "$repo/alpha/SKILL.md"
echo two > "$repo/beta/SKILL.md"
echo template > "$repo/templates/nested/SKILL.md"

run_install() { bash "$repo/install.sh" "$@"; }
check_link() { [[ -L $1 && $1 -ef $2 ]]; }
check_no_templates() {
    local profile name
    for profile in .claude .codex .gemini/config .claude-clean; do
        for name in templates nested; do
            [[ ! -e $HOME/$profile/skills/$name && ! -L $HOME/$profile/skills/$name ]]
        done
    done
}

run_install
[[ ! -e $HOME/.claude-clean ]]
for profile in .claude .codex .gemini/config; do
    for skill in alpha beta; do
        check_link "$HOME/$profile/skills/$skill" "$repo/$skill"
    done
    [[ ! -e $HOME/$profile/skills/ignored ]]
done
[[ -z $(run_install) ]]
check_no_templates
run_install --force
check_no_templates

# Start with old copies in a second profile, including a hidden extra file.
export HOME="$sandbox/migration"
clean=$HOME/.claude-clean/skills
codex=$HOME/.codex/skills
claude=$HOME/.claude/skills
outside=$sandbox/outside
mkdir -p "$clean/beta" "$codex" "$claude" "$outside" "$HOME/.gemini"
cp -R "$repo/alpha" "$clean"
ln "$repo/beta/SKILL.md" "$clean/beta/SKILL.md"
cp -R "$repo/alpha" "$repo/beta" "$codex"
echo local > "$codex/alpha/SKILL.md"
echo private > "$codex/beta/.notes"
echo keep > "$outside/sentinel"
ln -s "$outside" "$claude/alpha"
ln -s "$sandbox/absent" "$claude/beta"
ln -s "$outside" "$HOME/.gemini/config"

run_install 2>"$sandbox/warnings"
grep -q 'Skipping local content' "$sandbox/warnings"
check_link "$clean/alpha" "$repo/alpha"
check_link "$clean/beta" "$repo/beta"
[[ ! -L $codex/alpha && $(cat "$codex/alpha/SKILL.md") == local ]]
[[ ! -L $codex/beta && $(cat "$codex/beta/.notes") == private ]]
check_link "$claude/alpha" "$outside"
[[ -L $claude/beta && ! -e $claude/beta ]]
check_no_templates

run_install --force
check_no_templates
for skill in alpha beta; do
    check_link "$codex/$skill" "$repo/$skill"
    check_link "$claude/$skill" "$repo/$skill"
done
[[ $(cat "$outside/sentinel") == keep && ! -e $outside/skills ]]
[[ $(cat "$repo/alpha/SKILL.md") == one ]]
grep -qx local "$HOME"/.agent-skills-backup.*/alpha/SKILL.md
grep -qx private "$HOME"/.agent-skills-backup.*/beta/.notes
# A physical checkout reached through a home alias must never replace itself.
mkdir -p "$sandbox/real/.claude/skills"
ln -s "$sandbox/real" "$sandbox/alias"
export HOME="$sandbox/alias"
repo="$HOME/.claude/skills"
cp "$sandbox/test repo/install.sh" "$repo/"
cp -R "$sandbox/test repo/alpha" "$repo/"
run_install
run_install --force
[[ ! -L $repo/alpha && $(cat "$repo/alpha/SKILL.md") == one ]]
check_link "$HOME/.codex/skills/alpha" "$repo/alpha"

# Force a link failure after an identical copy has moved to backup.
export HOME="$sandbox/rollback"
mkdir -p "$HOME/.claude/skills" "$sandbox/bin"
cp -R "$repo/alpha" "$HOME/.claude/skills/"
printf '#!/bin/sh\nexit 1\n' > "$sandbox/bin/ln"
chmod +x "$sandbox/bin/ln"
if PATH="$sandbox/bin:$PATH" run_install; then exit 1; fi
[[ ! -L $HOME/.claude/skills/alpha && $(cat "$HOME/.claude/skills/alpha/SKILL.md") == one ]]
echo 'Symlink tests passed'
