#!/usr/bin/env bash

# Shared helpers for the Roundtable scripts.
# Repository layout: scripts/roundtable/*.sh

get_roundtable_repository_root() {
    local root
    root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
    [[ -e "$root/.git" ]] || { printf 'Could not identify the Git repository root from: %s\n' "$(dirname -- "${BASH_SOURCE[0]}")" >&2; return 1; }
    printf '%s\n' "$root"
}

convert_to_roundtable_slug() {
    local value=${1,,}
    printf '%s\n' "$value" | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

convert_to_yaml_string() {
    local value=$1
    [[ "$value" != *$'\r'* && "$value" != *$'\n'* ]] || { printf 'Titles cannot contain line breaks.\n' >&2; return 1; }
    value=${value//\\/\\\\}
    value=${value//\"/\\\"}
    printf '"%s"' "$value"
}

write_roundtable_new_file() {
    local path=$1 content=$2
    if ( set -o noclobber; printf '%s\n' "$content" > "$path" ) 2>/dev/null; then return 0; fi
    if [[ -e "$path" ]]; then printf 'The file already exists: %s\n' "$path" >&2; else printf 'Could not create file: %s\n' "$path" >&2; fi
    return 1
}

open_roundtable_file() {
    local path=$1
    if ! command -v code >/dev/null 2>&1; then printf "Created the file, but VS Code's 'code' command was not found: %s\n" "$path" >&2; return 0; fi
    if ! code --reuse-window "$path"; then printf 'Created the file, but VS Code could not open it: %s\n' "$path" >&2; fi
}
