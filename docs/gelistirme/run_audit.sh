#!/usr/bin/env bash
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

usage() {
    echo "Usage: $0 [--full] [--list] [suite ...]"
    echo "Default: all fast audits, stress and milestone suites, e2e_runner and faz67_smoke."
    echo "--full also enables playtime_measure and traversal_bot_audit."
    echo "Optional suite names (with or without .gd) limit the run to those suites."
}

full=false
list=false
requested=()
for arg in "$@"; do
    case "$arg" in
        --full) full=true ;;
        --list) list=true ;;
        -h|--help) usage; exit 0 ;;
        -*) usage >&2; exit 2 ;;
        *) requested+=("${arg%.gd}") ;;
    esac
done

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$root"
suites=()
for file in scripts/dev/*.gd; do
    name=${file##*/}
    case "$name" in
        traversal_bot_audit.gd) continue ;;
        *_audit.gd|stress_*.gd) suites+=("${name%.gd}") ;;
    esac
done
suites+=(m1_forensic_auditor_suite m1_stress_challenger2 m2_adversarial_forensic_suite
         m2_challenger1_stress audio_probe e2e_runner faz67_smoke)
if $full; then
    if [[ " ${suites[*]} " != *" v122_regression_audit "* ]]; then
        suites+=(v122_regression_audit)
    fi
    suites+=(playtime_measure traversal_bot_audit)
fi
if (( ${#requested[@]} )); then
    for name in "${requested[@]}"; do
        if [[ $name == *[!a-zA-Z0-9_]* || " ${suites[*]} " != *" $name "* ]]; then
            echo "Unknown or disabled suite: $name (see --full --list)" >&2
            exit 2
        fi
    done
    suites=("${requested[@]}")
fi
if $list; then
    printf '%s\n' "${suites[@]}"
    exit 0
fi

command -v godot >/dev/null || { echo "Godot missing" >&2; exit 127; }
logs=/tmp/trr_audit_logs
mkdir -p "$logs"
data=$(mktemp -d)
trap 'rm -rf -- "$data"' EXIT
export TORIMON_TEST=1
unset TORIMON_FORCE_TITLE TORIMON_SMOKE TORIMON_TIER TORIMON_MILESTONE
# Case matters: corrupt-save fixtures intentionally log "JSON parse error".
failure='SCRIPT ERROR|Parse Error|FAILURES=[1-9]|failures=[1-9]|(^|[[:space:]]|\])FAIL([[:space:]]|\[|$)'
failed=0
{
    printf '%-42s %5s %6s\n' SUITE RC RESULT
    for name in "${suites[@]}"; do
        log="$logs/$name.log"
        args=(--headless --path "$root")
        if [[ $name == faz67_smoke ]]; then
            export TORIMON_SMOKE=1
        else
            args+=(--script "res://scripts/dev/$name.gd")
        fi
        if [[ $name == start_flow_audit ]]; then export TORIMON_FORCE_TITLE=1; fi
        if [[ $name == v122_regression_audit ]]; then args+=(--verbose); fi
        rc=0
        XDG_DATA_HOME="$data/$name" timeout 180 godot "${args[@]}" >"$log" 2>&1 || rc=$?
        if (( rc == 124 )); then echo "FAIL timeout 180s (rc=124)" >>"$log"; fi
        unset TORIMON_FORCE_TITLE TORIMON_SMOKE
        status=PASS
        if (( rc != 0 )) || grep -Eq "$failure" "$log"; then
            status=FAIL
            ((failed+=1))
        elif [[ $name == v122_regression_audit ]] && grep -Eq "ObjectDB instance.*leaked|RID.*was leaked" "$log"; then
            status=FAIL
            ((failed+=1))
        fi
        printf '%-42s %5d %6s\n' "$name" "$rc" "$status"
    done
    printf 'PASS %d / FAIL %d / TOTAL %d  Logs: %s\n' "$((${#suites[@]} - failed))" "$failed" "${#suites[@]}" "$logs"
    (( failed == 0 ))
} | tee "$logs/summary.txt"
