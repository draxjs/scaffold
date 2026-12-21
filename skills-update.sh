#!/usr/bin/env bash
set -euo pipefail

submodule_path=".agents"
commit_message="Update shared AI skills"
create_commit="false"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --commit)
            create_commit="true"
            shift
            ;;
        --message|-m)
            if [[ $# -lt 2 ]]; then
                echo "Missing value for $1" >&2
                exit 1
            fi
            commit_message="$2"
            shift 2
            ;;
        --help|-h)
            cat <<'EOF'
Usage: ./skills-update.sh [--commit] [--message "Commit message"]

Initializes and synchronizes the .agents submodule with the shared Drax AI skills repository.

By default, it stages the updated .agents pointer when it changes.
Use --commit to also create the commit in this scaffold repository.
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$script_dir"

project_root="$(git rev-parse --show-toplevel)"

if [[ "$project_root" != "$script_dir" ]]; then
    echo "Run this script from the scaffold repository root: $project_root" >&2
    exit 1
fi

if [[ ! -f ".gitmodules" ]]; then
    echo "Missing .gitmodules file." >&2
    exit 1
fi

if ! git config --file .gitmodules --get-regexp '^submodule\..*\.path$' | awk '{print $2}' | grep -Fxq "$submodule_path"; then
    echo "The $submodule_path submodule is not configured in .gitmodules." >&2
    exit 1
fi

before="$(git rev-parse "HEAD:$submodule_path" 2>/dev/null || true)"

git submodule sync "$submodule_path"
git submodule update --init --recursive "$submodule_path"

if [[ -n "$(git -C "$submodule_path" status --short)" ]]; then
    echo "The $submodule_path submodule has local changes. Commit, stash, or discard them before syncing." >&2
    exit 1
fi

git submodule update --remote "$submodule_path"

after="$(git -C "$submodule_path" rev-parse HEAD)"

if [[ "$before" == "$after" ]]; then
    echo "$submodule_path is already synchronized at ${after:0:12}."
    exit 0
fi

git add "$submodule_path"

if [[ "$create_commit" == "true" ]]; then
    git commit -m "$commit_message" -- "$submodule_path"
    echo "$submodule_path synchronized from ${before:0:12} to ${after:0:12}."
    exit 0
fi

echo "$submodule_path synchronized from ${before:0:12} to ${after:0:12}."
echo "The updated submodule pointer is staged."
echo "Commit it with:"
echo "git commit -m \"$commit_message\""
