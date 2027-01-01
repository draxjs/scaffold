#!/usr/bin/env bash
set -euo pipefail

package_dirs="arch back front"
dry_run="false"
install="true"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            dry_run="true"
            shift
            ;;
        --no-install)
            install="false"
            shift
            ;;
        --help|-h)
            cat <<'EOF'
Usage: ./update-drax-dependencies.sh [--dry-run] [--no-install]

Updates @drax dependencies in arch, back and front package.json files when the latest npm version keeps the same major version.

Options:
  --dry-run      Show pending updates without writing files or running npm install.
  --no-install   Update package.json files without running npm install.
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

tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

spec_regex='^([~^]?)([0-9]+)\.([0-9]+)\.([0-9]+)'
version_regex='^([0-9]+)\.([0-9]+)\.([0-9]+)([-+][0-9A-Za-z.-]+)?$'

# Cache of "name version" lines (macOS ships bash 3.2, without associative arrays).
version_cache=""
latest_version=""

# Sets latest_version. Must not run in a subshell, or the cache would be lost.
fetch_latest_version() {
    latest_version="$(awk -v name="$1" '$1 == name { print $2; exit }' <<< "$version_cache")"

    if [[ -n "$latest_version" ]]; then
        return
    fi

    if ! latest_version="$(npm view "$1" version)"; then
        echo "Could not read latest version for $1" >&2
        exit 1
    fi

    if [[ -z "$latest_version" ]]; then
        echo "npm returned an empty version for $1" >&2
        exit 1
    fi

    version_cache+="$1 $latest_version"$'\n'
}

# Prints "line|name|spec" for each @drax dependency. Expects one entry per line, as npm formats it.
list_drax_dependencies() {
    awk -F'"' '
        /^[[:space:]]*"(dependencies|devDependencies|peerDependencies|optionalDependencies)"[[:space:]]*:[[:space:]]*\{/ { inside = 1; next }
        /\}/ { inside = 0 }
        inside && $2 ~ /^@drax\// { print NR "|" $2 "|" $4 }
    ' "$1"
}

changed_dirs=""
updates=""
skipped_major=""
skipped_unsupported=""

for package_dir in $package_dirs; do
    package_path="$package_dir/package.json"
    dependencies="$(list_drax_dependencies "$package_path")"
    edits=""

    while IFS='|' read -r line name spec; do
        [[ -n "$name" ]] || continue

        if [[ ! "$spec" =~ $spec_regex ]]; then
            skipped_unsupported+="- $package_dir: $name $spec"$'\n'
            continue
        fi

        prefix="${BASH_REMATCH[1]}"
        major="${BASH_REMATCH[2]}"
        minor="${BASH_REMATCH[3]}"
        patch="${BASH_REMATCH[4]}"

        fetch_latest_version "$name"

        if [[ ! "$latest_version" =~ $version_regex ]]; then
            skipped_unsupported+="- $package_dir: $name $latest_version"$'\n'
            continue
        fi

        latest_major="${BASH_REMATCH[1]}"
        latest_minor="${BASH_REMATCH[2]}"
        latest_patch="${BASH_REMATCH[3]}"

        if (( latest_major != major )); then
            skipped_major+="- $package_dir: $name $spec -> $latest_version"$'\n'
            continue
        fi

        if (( latest_minor < minor || (latest_minor == minor && latest_patch <= patch) )); then
            continue
        fi

        next_spec="$prefix$latest_version"
        edits+="${line}s|\"[^\"]*\"\\(,\\{0,1\\}[[:space:]]*\\)\$|\"$next_spec\"\\1|"$'\n'
        updates+="- $package_dir: $name $spec -> $next_spec"$'\n'
    done <<< "$dependencies"

    if [[ -n "$edits" ]]; then
        changed_dirs+="$package_dir "

        if [[ "$dry_run" == "false" ]]; then
            sed -e "$edits" "$package_path" > "$tmp_file"
            cat "$tmp_file" > "$package_path"
        fi
    fi
done

if [[ -z "$updates" ]]; then
    echo "No @drax dependencies need same-major updates."
elif [[ "$dry_run" == "true" ]]; then
    printf 'Pending @drax dependency updates:\n%s' "$updates"
else
    printf 'Updated @drax dependencies:\n%s' "$updates"
fi

if [[ -n "$skipped_major" ]]; then
    printf '\nSkipped major-version updates:\n%s' "$skipped_major"
fi

if [[ -n "$skipped_unsupported" ]]; then
    printf '\nSkipped unsupported version specs:\n%s' "$skipped_unsupported"
fi

if [[ "$dry_run" == "true" ]]; then
    printf '\nDry run complete. No files were changed and npm install was not run.\n'
    exit 0
fi

if [[ "$install" == "false" ]]; then
    exit 0
fi

for package_dir in $changed_dirs; do
    printf '\nRunning npm install in %s...\n' "$package_dir"
    (cd "$package_dir" && npm install)
done
