#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

title=${1:-}
category=${2:-}
if [[ -z "${title//[[:space:]]/}" ]]; then read -r -p 'Note title: ' title; fi
title="$(printf '%s' "$title" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
[[ -n "$title" ]] || { printf 'A note title is required.\n' >&2; exit 1; }
slug=$(convert_to_roundtable_slug "$title")
[[ -n "$slug" ]] || { printf 'Could not create a valid filename from the note title.\n' >&2; exit 1; }

repository_root=$(get_roundtable_repository_root)
notes_root="$repository_root/src/content/philes/volume-1"
[[ -d "$notes_root" ]] || { printf 'Notes directory does not exist: %s\n' "$notes_root" >&2; exit 1; }
mapfile -t categories < <(find "$notes_root" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | LC_ALL=C sort)
((${#categories[@]} > 0)) || { printf 'No note category directories were found under: %s\n' "$notes_root" >&2; exit 1; }
if [[ -z "${category//[[:space:]]/}" ]]; then
    printf 'Available note categories:\n'
    for i in "${!categories[@]}"; do printf '  %d. %s\n' "$((i + 1))" "${categories[$i]}"; done
    read -r -p 'Category (enter its name): ' category
fi
found=false
for item in "${categories[@]}"; do [[ "${item,,}" == "${category,,}" ]] && { found=true; category=$item; break; }; done
if [[ "$found" != true ]]; then printf "Unknown note category '%s'. Available categories: %s\n" "$category" "$(printf '%s, ' "${categories[@]}" | sed 's/, $//')" >&2; exit 1; fi

post_path="$notes_root/$category/$slug.phile"
[[ ! -e "$post_path" ]] || { printf 'A note already exists at: %s\n' "$post_path" >&2; exit 1; }
yaml_title=$(convert_to_yaml_string "$title")
content=$(printf '%s\n' '---' "title: $yaml_title" "date: $(date +%F)" '---' '' 'INTRODUCTION //' '' 'Write the article here.')
write_roundtable_new_file "$post_path" "$content"
printf 'Created note: %s\n' "$post_path"
open_roundtable_file "$post_path"
