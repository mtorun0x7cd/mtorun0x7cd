#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Mert Torun
# SPDX-License-Identifier: MIT
#
# Regression cases of the checks in tools/check.sh: each case copies the tracked
# files of the working tree, breaks one thing in the copy or in the repository
# made of it, runs one check on it and expects the exit code given below, so that
# a gap in the check shows as a case that passes when it should not. The
# unchanged copy must give 0, and an argument the script does not know must give
# 2.
#
#   tools/test-check.sh
#
# The copies are written under .tmp.nosync/test-check/, or under
# TEST_CHECK_WORK where that is set, one new directory per run, and kept there.
# Each copy is made a git repository of its own with every file in its index,
# because the setup check searches the tracked files with git grep, and a copy
# without one would search the repository around it instead. One secrets case
# leaves its copy without one, to see that the check refuses it.
# Needs git, tar and python3 (or $PYTHON).
#
# Exit status: 0 every case gave its expected exit code; 1 at least one did
# not; 2 a tool error, so that nothing was tested.

set -uo pipefail

PYTHON=${PYTHON:-python3}

# A git variable set by a caller, such as a hook, would point the git commands
# below at that repository instead of the copy.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR

cd "$(dirname "$0")/.." || exit 2
root=$(pwd)

for bin in git tar "$PYTHON"; do
    if ! command -v "$bin" >/dev/null 2>&1; then
        echo "test-check: $bin is not installed; nothing was tested" >&2
        exit 2
    fi
done

base=${TEST_CHECK_WORK:-"$root/.tmp.nosync/test-check"}
mkdir -p "$base" || exit 2
run=$(mktemp -d "$base/run.XXXXXX") || exit 2

# The tracked files go into one archive, from which every copy is unpacked. A
# pipe from one tar to another would fail now and then on a busy machine: the
# reader ends at the end mark of the archive, and the writer, still busy with
# the padding after it, then reports an error although the copy is whole.
archive=$run/files.tar
if ! git ls-files -z | tar --null -T - -cf "$archive"; then
    echo "test-check: the tracked files could not be read; nothing was tested" >&2
    exit 2
fi

# Each case: its name, the argument given to check.sh, the exit code expected,
# and a Python statement that changes the copy in the current directory.
# edit(path, old, new) replaces one occurrence and fails when the text is not
# found, so that a case cannot pass by changing nothing. The text that the
# readme and setup cases insert is put together from parts, because the setup
# check searches every tracked file but check.sh itself, this one included.
cases=(
    "unchanged|banner|0|pass"
    "served dark: no reduced-motion rule|banner|1|edit('docs/social_preview_dark.svg', '@media (prefers-reduced-motion: reduce){.h1, .h2, .h3, .h4, .h5, .k1, .k2, .k3, .k4{animation:none}}', '')"
    "served dark: h5 repeats without end|banner|1|edit('docs/social_preview_dark.svg', '.h5{animation-name:hold;animation-timing-function:steps(1, end);animation-iteration-count:1', '.h5{animation-name:hold;animation-timing-function:steps(1, end);animation-iteration-count:infinite')"
    "served light: h5 lasts 30 s|banner|1|edit('docs/social_preview_light.svg', 'animation-duration:4.3s}', 'animation-duration:30s}')"
    "served light: k1 left out of the reduced-motion rule|banner|1|edit('docs/social_preview_light.svg', '{.h1, .h2, .h3, .h4, .h5, .k1, .k2', '{.h1, .h2, .h3, .h4, .h5, .k2')"
    "served dark: animation inside a media rule|banner|1|edit('docs/social_preview_dark.svg', '@keyframes hold', '@media (min-width: 1px){.h5{animation-duration:30s}}@keyframes hold')"
    "served dark: important declaration|banner|1|edit('docs/social_preview_dark.svg', 'animation-duration:4.3s}', 'animation-duration:4.3s !important}')"
    "served light: animation shorthand|banner|1|edit('docs/social_preview_light.svg', '@keyframes hold', '.h5{animation:hold 30s infinite}@keyframes hold')"
    "served light: stale keyframes|banner|1|edit('docs/social_preview_light.svg', 'translateX(86.4px)}100%', 'translateX(90px)}100%')"
    "served dark: delay differs from the master|banner|1|edit('docs/social_preview_dark.svg', 'animation-delay:3.7s', 'animation-delay:3.6s')"
    "served dark: SMIL animation|banner|1|edit('docs/social_preview_dark.svg', '</svg>', '<animate attributeName=\"opacity\" values=\"0;1\" dur=\"1s\" repeatCount=\"indefinite\"/></svg>')"
    "served light: animation in a style attribute|banner|1|edit('docs/social_preview_light.svg', '<g ', '<g style=\"animation-name:hold;animation-duration:30s\" ', count=1)"
    "served light: a text element|banner|1|edit('docs/social_preview_light.svg', '</svg>', '<text>x</text></svg>')"
    "served dark: an external href|banner|1|edit('docs/social_preview_dark.svg', '</svg>', '<use href=\"https://example.org/a.svg#b\"/></svg>')"
    "master: h5 lasts 5.7 s|banner|1|edit('docs/social_preview.svg', '.h5 { animation-duration: 4.3s; }', '.h5 { animation-duration: 5.7s; }')"
    "README: alternative text drifts|banner|1|edit('README.md', 'A cursor rests at the next prompt.', 'A cursor blinks at the next prompt.')"
    "served light: broken XML|banner|2|edit('docs/social_preview_light.svg', '</svg>', '')"
    "unchanged|links|0|pass"
    "README: a picture that is missing|links|1|os.remove('docs/social_preview_light.png')"
    "README: a misspelt path|links|1|edit('README.md', 'srcset=\"docs/social_preview_dark.svg\"', 'srcset=\"docs/social_preview_drak.svg\"')"
    "README: a digit of a DOI changed in the address|links|1|edit('README.md', '](https://doi.org/10.57684/COS-1494)', '](https://doi.org/10.57684/COS-1949)')"
    "README: a repository under another name|links|1|edit('README.md', '](https://github.com/mtorun0x7cd/raven-one-simulink)', '](https://github.com/mtorun0x7cd/raven-one)')"
    "CONTRIBUTING.md: a heading that is missing|links|1|edit('CONTRIBUTING.md', '(SECURITY.md)', '(SECURITY.md#no-such-heading)')"
    "no Markdown file with a link|links|2|[edit(page, open(page, encoding='utf-8').read(), 'No link.\n') for page in ('README.md', 'SECURITY.md', 'CONTRIBUTING.md')]"
    "unchanged|readme|0|pass"
    "README: a placeholder|readme|1|edit('README.md', 'A cursor rests at the next prompt.', 'A cursor rests at the next prompt. {{' + 'PROMPT}}')"
    "unchanged|setup|0|pass"
    "CONTRIBUTING.md: a template comment|setup|1|edit('CONTRIBUTING.md', '## Checks', '<!-- TEMPLATE' + ': describe the checks -->\n\n## Checks')"
    "CONTRIBUTING.md: a placeholder|setup|1|edit('CONTRIBUTING.md', '## Checks', '## Checks of {{' + 'REPOSITORY}}')"
    "CONTRIBUTING.md: names the template|setup|1|edit('CONTRIBUTING.md', '## Checks', '## Checks\n\nAs in mtorun0x7cd/' + 'template.')"
    "docs/TEMPLATE.md left in place|setup|1|open('docs/TEMPLATE.md', 'w', encoding='utf-8').write('# Template\n')"
    "an argument that is not understood|nosuch|2|pass"
)

status=0
n=0

# Unpack the tracked files into a new folder, named in $copy.
new_copy() {
    n=$((n + 1))
    copy="$run/case$n"
    mkdir -p "$copy" || exit 2
    if ! tar -xf "$archive" -C "$copy"; then
        echo "test-check: the tracked files could not be copied; nothing was tested" >&2
        exit 2
    fi
}

# Make the copy a git repository with every file in its index.
make_repository() {
    if ! { git -C "$copy" init -q && git -C "$copy" add -A; } >"$copy.git.out" 2>&1; then
        echo "test-check: the copy of case '$name' could not be made a git repository; nothing was tested" >&2
        exit 2
    fi
}

# Commit the index of the copy. commit-tree runs no hook and signs nothing, so
# the settings of the machine do not reach the case.
make_commit() {
    local tree commit
    if ! { tree=$(git -C "$copy" write-tree) &&
        commit=$(git -C "$copy" -c user.name=test -c user.email=test@example.org commit-tree -m test "$tree") &&
        git -C "$copy" update-ref HEAD "$commit"; } 2>>"$copy.git.out"; then
        echo "test-check: the copy of case '$name' could not be committed; nothing was tested" >&2
        exit 2
    fi
}

# Run the check $check on the copy and compare its exit code with $want.
expect() {
    local rc=0
    bash "$copy/tools/check.sh" "$check" </dev/null >"$copy.out" 2>&1 || rc=$?
    if [ "$rc" -eq "$want" ]; then
        echo "ok    $check, $name: exit $rc"
    else
        echo "FAIL  $check, $name: exit $rc, expected $want (output in $copy.out)"
        status=1
    fi
}

for entry in "${cases[@]}"; do
    name=${entry%%|*}
    rest=${entry#*|}
    check=${rest%%|*}
    rest=${rest#*|}
    want=${rest%%|*}
    change=${rest#*|}
    new_copy
    if ! (cd "$copy" && "$PYTHON" -B -c "
import os, sys
def edit(path, old, new, count=-1):
    text = open(path, encoding='utf-8').read()
    if old not in text:
        sys.exit(f'{path}: text to replace not found: {old!r}')
    open(path, 'w', encoding='utf-8').write(text.replace(old, new, count))
$change
"); then
        echo "test-check: case '$name' could not be set up; nothing was tested" >&2
        exit 2
    fi
    make_repository
    expect
done

# The secrets cases differ in the repository around the files. gitleaks exits 0
# when it has read no commit, so a stand-in that always exits 0 takes its place:
# a case that expects 2 holds only if check.sh refuses before it runs gitleaks.
# A shallow clone is one whose .git/shallow names the commits it was cut at.
check=secrets
if ! { printf '#!/bin/sh\nexit 0\n' >"$run/gitleaks" && chmod +x "$run/gitleaks"; }; then
    echo "test-check: the stand-in for gitleaks could not be written; nothing was tested" >&2
    exit 2
fi
export GITLEAKS="$run/gitleaks"

name="the whole history" want=0
new_copy
make_repository
make_commit
expect

# The copies lie inside this repository, so git is kept from looking above them.
name="a folder that is no repository" want=2
new_copy
GIT_CEILING_DIRECTORIES=$run expect

name="a folder inside another repository" want=2
new_copy
make_repository
make_commit
if ! { mkdir "$copy/inside" && cp -R "$copy/tools" "$copy/inside/"; }; then
    echo "test-check: the folder of case '$name' could not be made; nothing was tested" >&2
    exit 2
fi
copy="$copy/inside"
expect

name="a repository without a commit" want=2
new_copy
make_repository
expect

name="a shallow clone" want=2
new_copy
make_repository
make_commit
git -C "$copy" rev-parse HEAD >"$copy/.git/shallow" || exit 2
expect

echo "test-check: $n cases in $run"
exit "$status"
