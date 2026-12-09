#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Mert Torun
# SPDX-License-Identifier: MIT
#
# Regression cases of `tools/check.sh banner`, `readme` and `setup`: each case
# copies the tracked files of the working tree, breaks one thing in the copy,
# runs one check on it and expects the exit code given below, so that a gap in
# the check shows as a case that passes when it should not. The unchanged copy
# must give 0, and an argument the script does not know must give 2.
#
#   tools/test-check.sh
#
# The copies are written under .tmp.nosync/test-check/, or under
# TEST_CHECK_WORK where that is set, one new directory per run, and kept there.
# Each copy is made a git repository of its own with every file in its index,
# because the setup check searches the tracked files with git grep, and a copy
# without one would search the repository around it instead.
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
for entry in "${cases[@]}"; do
    name=${entry%%|*}
    rest=${entry#*|}
    check=${rest%%|*}
    rest=${rest#*|}
    want=${rest%%|*}
    change=${rest#*|}
    n=$((n + 1))
    copy="$run/case$n"
    mkdir -p "$copy" || exit 2
    if ! git ls-files -z | tar --null -T - -cf - | tar -xf - -C "$copy"; then
        echo "test-check: the tracked files could not be copied; nothing was tested" >&2
        exit 2
    fi
    if ! (cd "$copy" && "$PYTHON" -B -c "
import sys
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
    if ! { git -C "$copy" init -q && git -C "$copy" add -A; } >"$copy.git.out" 2>&1; then
        echo "test-check: the copy of case '$name' could not be made a git repository; nothing was tested" >&2
        exit 2
    fi
    rc=0
    bash "$copy/tools/check.sh" "$check" </dev/null >"$copy.out" 2>&1 || rc=$?
    if [ "$rc" -eq "$want" ]; then
        echo "ok    $check, $name: exit $rc"
    else
        echo "FAIL  $check, $name: exit $rc, expected $want (output in $copy.out)"
        status=1
    fi
done
echo "test-check: $n cases in $run"
exit "$status"
