#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Mert Torun
# SPDX-License-Identifier: MIT
#
# The checks of this repository, one per argument, run the same way on a
# workstation and in the workflows under .github/workflows/, which call this
# script, so that each check is written once.
#
#   tools/check.sh markdown   lint the tracked Markdown files with
#                             markdownlint-cli2 and the rules of
#                             .markdownlint.jsonc (needs npx)
#   tools/check.sh readme     README.md carries no {{TOKEN}} placeholder
#   tools/check.sh setup      no file keeps a placeholder, a TEMPLATE: comment
#                             or a setup file of the project template, and no
#                             file but README.md, which lists the template
#                             among the repositories, names it
#   tools/check.sh banner     the two banners are drawn from flat shapes alone,
#                             so that they need no typeface, load nothing and
#                             stand still, and differ in their colours alone
#                             (needs python3)
#   tools/check.sh links      every link and picture of the Markdown files that
#                             points into this repository leads to a file it
#                             holds, and a link that names its target in its
#                             text leads to that target (needs python3)
#   tools/check.sh reuse      every file carries its licence and copyright, as
#                             REUSE 3.3 defines it (needs reuse, or $REUSE)
#   tools/check.sh secrets    gitleaks finds no secret in the history, with the
#                             rules of .gitleaks.toml (needs gitleaks, or
#                             $GITLEAKS, and a clone with the whole history)
#   tools/check.sh all        each check above in turn (the default)
#
# This repository backs a profile page and is not a citable artefact, so it
# carries no CITATION.cff and no citation check.
#
# Exit status: 0 the check holds; 1 a finding; 2 a tool error: an argument that
# is not understood, a tool that is missing or fails, or a file or a history
# that cannot be read whole, so that nothing was checked; 3 skipped. A tool
# error is never reported as a finding or as a pass. For "all", 2 beats 1, 1
# beats 0, and 3 is returned only when every check was skipped. This script
# writes nothing.

set -uo pipefail

MARKDOWNLINT_VERSION=0.25.0
PYTHON=${PYTHON:-python3}
REUSE=${REUSE:-reuse}
GITLEAKS=${GITLEAKS:-gitleaks}

cd "$(dirname "$0")/.." || exit 2

# The files are the ones git tracks: a glob would also read what lies ignored
# under .tmp.nosync/, and a fault there is none of this repository. npx also
# exits 1 when it cannot fetch or start the tool, so an exit code counts only
# once the pinned markdownlint-cli2 has printed its banner, which opens its
# standard output.
check_markdown() {
    if ! command -v npx >/dev/null 2>&1; then
        echo "markdown: npx is not installed; nothing was linted" >&2
        return 2
    fi
    local rc=0 report file files=()
    while IFS= read -r -d '' file; do
        files+=("$file")
    done < <(git ls-files -z -- '*.md')
    if [ "${#files[@]}" -eq 0 ]; then
        echo "markdown: git lists no Markdown file; nothing was linted" >&2
        return 2
    fi
    report=$(npx --yes "markdownlint-cli2@${MARKDOWNLINT_VERSION}" "${files[@]}") || rc=$?
    if [ -n "$report" ]; then
        printf '%s\n' "$report"
    fi
    case $report in
        "markdownlint-cli2 v${MARKDOWNLINT_VERSION} "*) ;;
        *) echo "markdown: markdownlint-cli2 ${MARKDOWNLINT_VERSION} did not start (exit code $rc); nothing was linted" >&2
           return 2 ;;
    esac
    case $rc in
        0) return 0 ;;
        1) echo "markdown: the files above break a rule of .markdownlint.jsonc" >&2; return 1 ;;
        *) echo "markdown: markdownlint-cli2 failed with exit code $rc" >&2; return 2 ;;
    esac
}

# grep exits 0 on a match, 1 on none and 2 on an error.
check_readme() {
    local rc=0
    grep -nE '\{\{[A-Z0-9_]+\}\}' README.md || rc=$?
    case $rc in
        0) echo "readme: README.md carries the placeholders above" >&2; return 1 ;;
        1) echo "readme: README.md carries no placeholder"; return 0 ;;
        *) echo "readme: grep failed with exit code $rc" >&2; return 2 ;;
    esac
}

# This file names the patterns it searches for, so it is left out of the
# search. README.md links the template as one of the repositories of the
# account, so only the template's name is allowed there.
check_setup() {
    local status=0 path rc=0
    for path in docs/TEMPLATE.md docs/README.template.md docs/CITATION.template.cff; do
        if [ -e "$path" ]; then
            echo "setup: $path is still present" >&2
            status=1
        fi
    done
    git grep -nIE '\{\{[A-Z0-9_]+\}\}|TEMPLATE:' -- ':(exclude)tools/check.sh' || rc=$?
    case $rc in
        0) echo "setup: the lines above still carry template text" >&2; status=1 ;;
        1) ;;
        *) echo "setup: git grep failed with exit code $rc" >&2; return 2 ;;
    esac
    rc=0
    git grep -nI 'mtorun0x7cd/template' -- ':(exclude)tools/check.sh' ':(exclude)README.md' || rc=$?
    case $rc in
        0) echo "setup: the lines above name the template" >&2; status=1 ;;
        1) ;;
        *) echo "setup: git grep failed with exit code $rc" >&2; return 2 ;;
    esac
    if [ "$status" -eq 0 ]; then
        echo "setup: no placeholder and no template text is left"
    fi
    return "$status"
}

# GitHub shows the banner through <picture>, where an SVG loads nothing, one file
# for the dark page and one for the light. Both are drawn from flat shapes alone:
# without text they need no typeface, and without a style sheet, a script or an
# animation nothing in them moves. A change drawn in one file only would show
# half the visitors another banner, so all but the colours is compared.
check_banner() {
    if ! command -v "$PYTHON" >/dev/null 2>&1; then
        echo "banner: $PYTHON is not installed; nothing was checked" >&2
        return 2
    fi
    "$PYTHON" -B - <<'PYEOF'
import re
import sys
import xml.etree.ElementTree as ET

BANNERS = ("docs/banner.svg", "docs/banner-light.svg")
SHAPES = {"svg", "g", "rect"}
ATTRIBUTES = {"width", "height", "viewBox", "shape-rendering", "x", "y", "fill"}

findings = []
shapes = []
for banner in BANNERS:
    try:
        drawing = list(ET.parse(banner).iter())
    except (OSError, ET.ParseError) as error:
        print(f"banner: {banner}: {error}; nothing was checked", file=sys.stderr)
        sys.exit(2)
    for element in drawing:
        tag = element.tag.replace("{http://www.w3.org/2000/svg}", "")
        if tag not in SHAPES:
            findings.append(f"{banner}: a <{tag}> element, which is no flat shape")
        for name, value in element.attrib.items():
            if name not in ATTRIBUTES or (name == "fill" and not re.fullmatch("#[0-9a-f]{6}", value)):
                findings.append(f"{banner}: <{tag} {name}={value!r}>, which is no size, place or literal colour")
    shapes.append([(e.tag, {**e.attrib, "fill": "fill" in e.attrib}) for e in drawing])
if shapes[0] != shapes[1]:
    findings.append(f"{BANNERS[1]}: differs from {BANNERS[0]} in more than its colours")
for finding in findings:
    print(finding, file=sys.stderr)
if findings:
    print(f"banner: {len(findings)} finding(s)", file=sys.stderr)
    sys.exit(1)
print(f"banner: {' and '.join(BANNERS)} are drawn from the same {len(shapes[0])} flat shapes and groups alone")
PYEOF
    local rc=$?
    case $rc in
        0|1) return "$rc" ;;
        *) return 2 ;;
    esac
}

# GitHub shows a picture it does not find as its alternative text, and a wrong
# digit in a DOI as a dead link, so both are found here. A path is held against
# the files git tracks, which are the ones GitHub has, and a fragment against
# the headings of the file. A link whose text is one word, or ends with an
# address or an identifier, must lead to an address that ends the same way. An
# address outside this repository is not opened: a site that is down for an
# hour would turn the check red without a fault here.
check_links() {
    if ! command -v "$PYTHON" >/dev/null 2>&1; then
        echo "links: $PYTHON is not installed; nothing was checked" >&2
        return 2
    fi
    "$PYTHON" -B - <<'PYEOF'
import os
import posixpath
import re
import subprocess
import sys

PICTURE = re.compile(r"!\[([^\[\]]*)\]\(([^()\s]+)\)")
LINK = re.compile(r"\[([^\[\]]+)\]\(([^()\s]+)\)")
ATTRIBUTE = re.compile(r'\b(?:src|srcset|href)="([^"\s]+)"')
FENCE = re.compile(r"^ *```.*?^ *```$", flags=re.S | re.M)
COMMENT = re.compile(r"<!--.*?-->", flags=re.S)


def read(path):
    with open(path, encoding="utf-8") as page:
        return COMMENT.sub("", FENCE.sub("", page.read()))


def anchors(path):
    """The fragments GitHub gives to the headings of a Markdown file."""
    headings = re.findall(r"^#+ +(.*?) *$", read(path), flags=re.M)
    return {re.sub(r"[^\w\- ]", "", heading.lower()).replace(" ", "-") for heading in headings}


try:
    listed = subprocess.run(["git", "ls-files", "-z"], capture_output=True, text=True, check=True)
    tracked = {path for path in listed.stdout.split("\0") if os.path.isfile(path)}
    pages = {path: read(path) for path in sorted(tracked) if path.endswith(".md")}
except (OSError, subprocess.CalledProcessError) as error:
    print(f"links: {error}; nothing was checked", file=sys.stderr)
    sys.exit(2)

findings = []
count = here = named = 0
for page, text in pages.items():
    # A picture within a link lends the link its alternative text.
    pictures = [target for _, target in PICTURE.findall(text)] + ATTRIBUTE.findall(text)
    links = LINK.findall(PICTURE.sub(r"\1", text)) + [("", target) for target in pictures]
    count += len(links)
    for label, target in links:
        address, _, fragment = target.partition("#")
        if not re.match(r"[a-z]+:", address):
            here += 1
            path = posixpath.normpath(posixpath.join(posixpath.dirname(page), address)) if address else page
            if path not in tracked:
                findings.append(f"{page}: {target} leads to no file of this repository")
            elif fragment and fragment not in anchors(path):
                findings.append(f"{page}: {target} leads to no heading of {path}")
        words = label.replace("`", "").split()
        if words and (len(words) == 1 or re.search(r"[0-9./]", words[-1])):
            named += 1
            if not address.lower().endswith(words[-1].lower()):
                findings.append(f"{page}: the link '{label}' leads to {target}")

if not count:
    print("links: no link was found; nothing was checked", file=sys.stderr)
    sys.exit(2)
for finding in findings:
    print(finding, file=sys.stderr)
if findings:
    print(f"links: {len(findings)} finding(s)", file=sys.stderr)
    sys.exit(1)
print(f"links: of {count} links and pictures in {len(pages)} Markdown files, {here} lead to a file of this repository and {named} to the target their text names")
PYEOF
    local rc=$?
    case $rc in
        0|1) return "$rc" ;;
        *) return 2 ;;
    esac
}

# Python also exits 1 when reuse crashes, for example on a missing library,
# so an exit code counts only once reuse has printed its whole report: the
# JSON report carries the key "non_compliant" and is printed only at the end.
check_reuse() {
    if ! command -v "$REUSE" >/dev/null 2>&1; then
        echo "reuse: $REUSE is not installed; nothing was checked" >&2
        return 2
    fi
    local rc=0 report
    report=$("$REUSE" lint --json) || rc=$?
    case $report in
        *'"non_compliant":'*) ;;
        *) echo "reuse: reuse lint gave no report (exit code $rc); nothing was checked" >&2
           return 2 ;;
    esac
    case $rc in
        0) echo "reuse: every file carries its licence and copyright information"; return 0 ;;
        1) "$REUSE" lint --lines || true
           echo "reuse: the files above lack licence or copyright information" >&2; return 1 ;;
        *) echo "reuse: reuse failed with exit code $rc" >&2; return 2 ;;
    esac
}

# gitleaks also exits 0 when it has read no commit, scans the history of a
# repository around this folder when the folder is none itself, and reads only
# what a shallow clone holds, so all three are refused before it runs. It
# reports a find with the exit code given here, 9, so that any other failure is
# told apart as a tool error.
check_secrets() {
    if ! command -v "$GITLEAKS" >/dev/null 2>&1; then
        echo "secrets: $GITLEAKS is not installed; nothing was scanned" >&2
        return 2
    fi
    local rc=0 prefix
    if ! prefix=$(git rev-parse --show-prefix) || [ -n "$prefix" ]; then
        echo "secrets: this folder is not the top of a git repository; nothing was scanned" >&2
        return 2
    fi
    if ! git rev-parse --verify --quiet HEAD >/dev/null; then
        echo "secrets: the repository holds no commit; nothing was scanned" >&2
        return 2
    fi
    if [ "$(git rev-parse --is-shallow-repository)" != false ]; then
        echo "secrets: the clone is shallow and lacks a part of the history; nothing was scanned" >&2
        return 2
    fi
    "$GITLEAKS" git --no-banner --redact --exit-code 9 --config .gitleaks.toml . || rc=$?
    case $rc in
        0) return 0 ;;
        9) echo "secrets: gitleaks found a potential secret in the history" >&2; return 1 ;;
        *) echo "secrets: gitleaks failed with exit code $rc" >&2; return 2 ;;
    esac
}

run_all() {
    local worst=0 ran=0 name rc
    for name in markdown readme setup banner links reuse secrets; do
        rc=0
        "check_$name" || rc=$?
        echo "== $name: exit $rc"
        if [ "$rc" -ne 3 ]; then
            ran=1
        fi
        if [ "$rc" -eq 2 ]; then
            worst=2
        elif [ "$rc" -eq 1 ] && [ "$worst" -ne 2 ]; then
            worst=1
        fi
    done
    if [ "$ran" -eq 0 ]; then
        return 3
    fi
    return "$worst"
}

if [ "$#" -gt 1 ]; then
    echo "usage: tools/check.sh [markdown|readme|setup|banner|links|reuse|secrets|all]" >&2
    exit 2
fi
case "${1:-all}" in
    markdown|readme|setup|banner|links|reuse|secrets) "check_$1" ;;
    all) run_all ;;
    *) echo "usage: tools/check.sh [markdown|readme|setup|banner|links|reuse|secrets|all]" >&2
       exit 2 ;;
esac
