#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

invoke_git_checked() {
    local step=$1 output status
    shift
    if output=$(git "$@"); then
        [[ -z "$output" ]] || printf '%s\n' "$output"
    else
        status=$?
        printf '%s failed (exit code %d):\n%s\n' "$step" "$status" "$output" >&2
        return "$status"
    fi
}

repository_root=$(get_roundtable_repository_root)
cd "$repository_root"
git_root=$(invoke_git_checked 'Identifying the repository' rev-parse --show-toplevel)
[[ "$(realpath "$git_root")" == "$(realpath "$repository_root")" ]] || { printf 'The script resolved a different Git repository than expected: %s\n' "$git_root" >&2; exit 1; }
branch=$(invoke_git_checked 'Reading the current branch' branch --show-current)
[[ "$branch" == main ]] || { printf 'Publishing is only allowed from main. Current branch: %s\n' "$branch" >&2; exit 1; }
remote_url=$(invoke_git_checked 'Checking the origin remote' remote get-url origin)
case "$remote_url" in
    https://github.com/coldhanded/coldhanded.github.io|https://github.com/coldhanded/coldhanded.github.io.git|git@github.com:coldhanded/coldhanded.github.io|git@github.com:coldhanded/coldhanded.github.io.git|ssh://git@github.com/coldhanded/coldhanded.github.io|ssh://git@github.com/coldhanded/coldhanded.github.io.git) ;;
    *) printf 'Unexpected origin remote: %s\n' "$remote_url" >&2; exit 1 ;;
esac

printf 'Fetching origin/main...\n'
invoke_git_checked 'Fetching origin/main' fetch origin main --quiet >/dev/null
counts=$(invoke_git_checked 'Comparing local and remote history' rev-list --left-right --count origin/main...HEAD)
read -r behind ahead <<< "$counts"
[[ "$behind" =~ ^[0-9]+$ && "$ahead" =~ ^[0-9]+$ ]] || { printf 'Could not interpret the local/remote commit counts.\n' >&2; exit 1; }
if (( behind > 0 && ahead > 0 )); then printf 'Local and remote main have diverged (local is %d ahead and %d behind). Reconcile the histories before publishing.\n' "$ahead" "$behind" >&2; exit 1; fi
if (( behind > 0 )); then printf 'origin/main is %d commit(s) ahead. Update local main before publishing.\n' "$behind" >&2; exit 1; fi
if (( ahead > 0 )); then printf 'Warning: local main is already %d commit(s) ahead of origin/main. Those commits will also be pushed.\n' "$ahead" >&2; fi

changes=$(invoke_git_checked 'Reading Git status' status --short --untracked-files=all)
if [[ -z "$changes" && "$ahead" == 0 ]]; then printf 'Nothing to publish.\n'; exit 0; fi
printf '\nChanges to publish:\n%s\n\n' "$changes"
read -r -p 'Build and publish these changes? [y/N] ' confirmation
[[ "$confirmation" =~ ^([Yy]|[Yy][Ee][Ss])$ ]] || { printf 'Canceled.\n'; exit 0; }
if (($#)); then commit_message="$*"; else read -r -p 'Commit message: ' commit_message; fi
[[ -n "${commit_message//[[:space:]]/}" ]] || { printf 'A commit message is required.\n' >&2; exit 1; }

command -v pnpm >/dev/null 2>&1 || { printf 'pnpm was not found in PATH.\n' >&2; exit 1; }
printf '\nRunning the production build...\n'
pnpm build || { printf 'Production build failed. Nothing was staged or committed.\n' >&2; exit 1; }
invoke_git_checked 'Staging changes' add --all >/dev/null
if git diff --cached --quiet; then diff_status=0; else diff_status=$?; fi
if (( diff_status == 1 )); then
    invoke_git_checked 'Creating the commit' commit -m "$commit_message"
elif (( diff_status != 0 )); then
    printf 'Could not inspect staged changes (exit code %d).\n' "$diff_status" >&2
    exit "$diff_status"
elif (( ahead == 0 )); then
    printf 'The build completed, but there are no staged changes to commit.\n'
    exit 0
fi
invoke_git_checked 'Pushing to GitHub' push origin main
printf '\nPublished successfully.\n'
