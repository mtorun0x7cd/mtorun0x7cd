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
    "banner: a text element|banner|1|edit('docs/banner.svg', '</svg>', '<text>x</text></svg>')"
    "banner: a picture from elsewhere|banner|1|edit('docs/banner.svg', '</svg>', '<image href=\"https://example.org/a.png\"/></svg>')"
    "banner: an animation|banner|1|edit('docs/banner.svg', '</svg>', '<animate attributeName=\"x\" values=\"0;1\" dur=\"1s\" repeatCount=\"indefinite\"/></svg>')"
    "banner: a style attribute|banner|1|edit('docs/banner.svg', '<g ', '<g style=\"animation:move 1s infinite\" ', count=1)"
    "banner: a fill that is no colour|banner|1|edit('docs/banner.svg', 'fill=\"#e6e4df\"', 'fill=\"url(#shade)\"')"
    "banner: broken XML|banner|2|edit('docs/banner.svg', '</svg>', '')"
    "banner: the file is missing|banner|2|os.remove('docs/banner.svg')"
    "banner: a text element in the light file|banner|1|edit('docs/banner-light.svg', '</svg>', '<text>x</text></svg>')"
    "banner: a shape moved in one file alone|banner|1|edit('docs/banner-light.svg', '<rect x=\"0\" y=\"360\"', '<rect x=\"12\" y=\"360\"')"
    "banner: the light file is missing|banner|2|os.remove('docs/banner-light.svg')"
    "unchanged|links|0|pass"
    "README: a picture that is missing|links|1|os.remove('docs/banner.svg')"
    "README: a misspelt path|links|1|edit('README.md', 'src=\"docs/banner-light.svg\"', 'src=\"docs/baner.svg\"')"
    "README: a digit of a DOI changed in the address|links|1|edit('README.md', '](https://doi.org/10.57684/COS-1494)', '](https://doi.org/10.57684/COS-1949)')"
    "README: a repository under another name|links|1|edit('README.md', '](https://github.com/mtorun0x7cd/raven-one-simulink)', '](https://github.com/mtorun0x7cd/raven-one)')"
    "CONTRIBUTING.md: a heading that is missing|links|1|edit('CONTRIBUTING.md', '(SECURITY.md)', '(SECURITY.md#no-such-heading)')"
    "no Markdown file with a link|links|2|[edit(page, open(page, encoding='utf-8').read(), 'No link.\n') for page in ('README.md', 'SECURITY.md', 'CONTRIBUTING.md')]"
    "unchanged|readme|0|pass"
    "README: a placeholder|readme|1|edit('README.md', '## Publications', '## Publications of {{' + 'AUTHOR}}')"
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

# Add a file with one line to the copy.
plant() { # <path> <line>
    if ! { mkdir -p "$(dirname "$copy/$1")" && printf '%s\n' "$2" >"$copy/$1"; }; then
        echo "test-check: the file of case '$name' could not be written; nothing was tested" >&2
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
# when it has read no commit, so a stand-in that does the same takes its place:
# a case that expects 2 holds only if check.sh refuses before it runs gitleaks.
# The stand-in takes a committed file named planted.txt for a secret and ends
# with the exit code check.sh asks for, as gitleaks does.
# A shallow clone is one whose .git/shallow names the commits it was cut at.
check=secrets
# shellcheck disable=SC2016 # the stand-in expands these when it runs
if ! { printf '%s\n' '#!/bin/sh' 'git ls-tree -r --name-only HEAD | grep -qx planted.txt || exit 0' \
        'while [ "$#" -gt 1 ]; do' '[ "$1" = --exit-code ] && exit "$2"' 'shift' 'done' 'exit 1' >"$run/gitleaks" &&
    chmod +x "$run/gitleaks"; }; then
    echo "test-check: the stand-in for gitleaks could not be written; nothing was tested" >&2
    exit 2
fi
export GITLEAKS="$run/gitleaks"

name="the whole history" want=0
new_copy
make_repository
make_commit
expect

name="a secret in the history" want=1
new_copy
plant planted.txt 'planted'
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

# The markdown cases take a stand-in for npx, which would load the linter from
# the network. It prints the banner the check waits for and finds a fault as soon
# as it is given a glob, a file under .tmp.nosync/, which git ignores, or a file
# with a heading that lacks its space.
check=markdown
mkdir "$run/bin" || exit 2
# shellcheck disable=SC2016 # the stand-in expands these when it runs
if ! { printf '%s\n' '#!/bin/sh' 'echo "markdownlint-cli2 v${2#*@} (stand-in)"' 'shift 2' 'for file; do' \
        'case $file in *"*"* | .tmp.nosync/*) exit 1 ;; esac' 'grep -q "^#[^# ]" "$file" && exit 1' 'done' 'exit 0' >"$run/bin/npx" && chmod +x "$run/bin/npx"; }; then
    echo "test-check: the stand-in for npx could not be written; nothing was tested" >&2
    exit 2
fi

name="a fault in an ignored file" want=0
new_copy
plant .tmp.nosync/draft.md '#No heading'
make_repository
PATH="$run/bin:$PATH" expect

name="a fault in a tracked file" want=1
new_copy
plant docs/draft.md '#No heading'
make_repository
PATH="$run/bin:$PATH" expect

# The reuse cases take a stand-in for reuse, which Python would have to install.
# It prints the key the check waits for and finds a file without a licence where
# the copy holds one named unlicensed.txt.
check=reuse
if ! { printf '%s\n' '#!/bin/sh' "echo '\"non_compliant\":'" '[ ! -e unlicensed.txt ]' >"$run/reuse" && chmod +x "$run/reuse"; }; then
    echo "test-check: the stand-in for reuse could not be written; nothing was tested" >&2
    exit 2
fi
export REUSE="$run/reuse"

name="unchanged" want=0
new_copy
make_repository
expect

name="a file without a licence" want=1
new_copy
plant unlicensed.txt 'no licence'
make_repository
expect

echo "test-check: $n cases in $run"
exit "$status"
