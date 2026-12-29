#!/usr/bin/bash
# shellcheck disable=SC1091,SC2329

set -u

source "$(dirname "$0")/../holo-update"

failures=0

assert_status() {
    local expected=$1
    shift
    local actual=0
    "$@" >/dev/null 2>&1 || actual=$?
    if (( actual != expected )); then
        printf 'FAIL: expected status %s, got %s: %s\n' "$expected" "$actual" "$*" >&2
        failures=$((failures + 1))
    fi
}

assert_status 0 main --supports-duplicate-detection
assert_status 0 main --enable-duplicate-detection --supports-duplicate-detection
assert_status 2 main unsupported

check_repo_updates() { return 2; }
command() { return 1; }
assert_status 7 check_updates_locked

check_repo_updates() { printf 'linux-cachyos 1 -> 2\n'; }
assert_status 0 check_updates_locked

check_repo_updates() { return 2; }
command() { [[ $1 == -v && $2 == paru ]]; }
check_aur_updates() { printf 'example-aur 1 -> 2\n'; }
assert_status 0 check_updates_locked

# A failing AUR check must not hide or block the repository result.
check_aur_updates() { return 1; }
assert_status 7 check_updates_locked

check_repo_updates() { printf 'linux-cachyos 1 -> 2\n'; }
assert_status 0 check_updates_locked

check_repo_updates() { return 1; }
check_aur_updates() { return 0; }
assert_status 1 check_updates_locked

if (( failures != 0 )); then
    exit 1
fi

echo "All updater tests passed"
