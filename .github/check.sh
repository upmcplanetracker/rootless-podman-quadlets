#!/usr/bin/env bash
# Runs Podman's own Quadlet generator over every file, in the groups people copy them in:
# each app alone, each stack, and each stack with its optional files.
# Usage: .github/check.sh       (needs Podman 5.3 or newer, starts nothing)
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

quadlet=${QUADLET:-/usr/libexec/podman/quadlet}
[[ -x $quadlet ]] || { echo "$quadlet not found: is Podman installed?" >&2; exit 1; }
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failed=0

fail() {
    echo "FAIL $1"
    [[ -z ${2-} ]] || printf '     %s\n' "${2//$'\n'/$'\n'     }"
    failed=1
}

# check NAME FILE...
check() {
    local name=$1 out problems
    shift
    rm -rf "$tmp/units"
    mkdir "$tmp/units"
    cp "$@" "$tmp/units/"
    out=$(QUADLET_UNIT_DIRS="$tmp/units" "$quadlet" --user --dryrun 2>&1 >/dev/null)
    local status=$?
    problems=$(grep -v 'Loading source unit file' <<<"$out")
    # Warnings count too: they are about things like a short image name.
    if ((status != 0)) || [[ -n $problems ]]; then
        fail "$name" "${problems//"$tmp/units/"/}"
    else
        echo "ok   $name"
    fi
}

for file in apps/*; do check "$file" "$file"; done
for stack in stacks/*/; do
    stack=${stack%/}
    files=("$stack"/*.*)
    check "$stack" "${files[@]}"
    [[ ! -d $stack/optional ]] || check "$stack with optional" "${files[@]}" "$stack"/optional/*
done

# They all end up in one folder, so two files must never have the same name.
files=(apps/* stacks/*/*.* stacks/*/optional/*)
double=$(printf '%s\n' "${files[@]##*/}" | sort | uniq -d)
[[ -z $double ]] || fail "file name used twice" "$double"

# The README lists every app and stack.
# shellcheck disable=SC2016  # backticks of Markdown
listed=$(grep -E '^\*\*`(apps|stacks)/`\*\*' README.md)
for path in apps/* stacks/*; do
    name=${path##*/}
    name=${name%.container}
    [[ $listed$'\n' =~ " $name"[,$'\n'] ]] || fail "$name is not in the README"
done

exit "$failed"
