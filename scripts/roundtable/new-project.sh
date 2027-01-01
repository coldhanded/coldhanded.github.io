#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

title=${1:-}
if [[ -z "${title//[[:space:]]/}" ]]; then read -r -p 'Project title: ' title; fi
title="$(printf '%s' "$title" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
[[ -n "$title" ]] || { printf 'A project title is required.\n' >&2; exit 1; }
slug=$(convert_to_roundtable_slug "$title")
[[ -n "$slug" ]] || { printf 'Could not create a valid filename from the project title.\n' >&2; exit 1; }

repository_root=$(get_roundtable_repository_root)
projects_directory="$repository_root/src/content/philes/volume-0"
[[ -d "$projects_directory" ]] || { printf 'Projects directory does not exist: %s\n' "$projects_directory" >&2; exit 1; }
post_path="$projects_directory/$slug.phile"
[[ ! -e "$post_path" ]] || { printf 'A project already exists at: %s\n' "$post_path" >&2; exit 1; }

next_order=0
for file in "$projects_directory"/*.phile; do
    [[ -f "$file" ]] || continue
    match=$(sed -nE 's/^order:[[:space:]]*([0-9]+)[[:space:]]*$/\1/p' "$file" | head -n 1)
    [[ -n "$match" ]] || { printf 'Could not find a valid non-negative order value in: %s\n' "$file" >&2; exit 1; }
    match=$((10#$match))  # "08" is not octal
    (( match >= next_order )) && next_order=$((match + 1))
done

yaml_title=$(convert_to_yaml_string "$title")
content=$(printf '%s\n' '---' "title: $yaml_title" "date: $(date +%F)" "order: $next_order" '---' '' 'STATUS //' '' '  Active' '' 'STACK //' '' '  Add project stack here' '' 'Write the project overview here.')
write_roundtable_new_file "$post_path" "$content"
printf 'Created project %s: %s\n' "$next_order" "$post_path"
open_roundtable_file "$post_path"
