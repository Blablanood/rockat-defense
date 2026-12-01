#!/usr/bin/env bash
# Rockat Defense — Release Helper Script
# Usage: ./scripts/release.sh [patch|minor|major|version] [--tag-only]

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_GODOT="$PROJECT_ROOT/project.godot"
CHANGELOG="$PROJECT_ROOT/docs/CHANGELOG.md"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() { echo -e "${BLUE}[INFO]${NC} $*"; }
log_success() { echo -e "${GREEN}[OK]${NC} $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

get_current_version() {
    grep '^config/version=' "$PROJECT_GODOT" | sed 's/config\/version="\(.*\)"/\1/'
}

bump_version() {
    local current="$1"
    local bump_type="$2"
    IFS='.' read -r major minor patch <<< "$current"
    # Strip any prerelease suffix from patch
    patch="${patch%%-*}"
    case "$bump_type" in
        major) major=$((major + 1)); minor=0; patch=0 ;;
        minor) minor=$((minor + 1)); patch=0 ;;
        patch) patch=$((patch + 1)) ;;
        *) log_error "Invalid bump type: $bump_type"; exit 1 ;;
    esac
    echo "$major.$minor.$patch"
}

update_project_version() {
    local version="$1"
    sed -i "s/^config\/version=.*/config\/version=\"$version\"/" "$PROJECT_GODOT"
    log_success "Updated project.godot to version $version"
}

update_changelog() {
    local version="$1"
    local date_str=$(date +%Y-%m-%d)
    # Replace [Unreleased] with [version] - date
    sed -i "s/^## \[Unreleased\]/## [$version] - $date_str/" "$CHANGELOG"
    # Add new [Unreleased] section at top
    sed -i "/^## \[$version\] - $date_str/i ## [Unreleased]\n" "$CHANGELOG"
    log_success "Updated CHANGELOG.md"
}

run_validation() {
    log_info "Running validation..."
    cd "$PROJECT_ROOT"
    godot --headless --editor --quit --path . || { log_error "Project validation failed"; exit 1; }
    godot --headless --path . res://tests/smoke_test.tscn | grep -q "SMOKE TEST: 50 passed, 0 failed" || { log_error "Smoke test failed"; exit 1; }
    log_success "Validation passed"
}

main() {
    local bump_type="${1:-}"
    local tag_only=false

    if [[ "$bump_type" == "--tag-only" ]]; then
        tag_only=true
        bump_type="${2:-}"
    elif [[ "${2:-}" == "--tag-only" ]]; then
        tag_only=true
    fi

    local current_version=$(get_current_version)
    log_info "Current version: $current_version"

    if [[ -z "$bump_type" ]]; then
        echo "Usage: $0 [patch|minor|major|<version>] [--tag-only]"
        echo "  patch   - Bug fixes (1.0.0 -> 1.0.1)"
        echo "  minor   - New features (1.0.0 -> 1.1.0)"
        echo "  major   - Breaking changes (1.0.0 -> 2.0.0)"
        echo "  <ver>   - Explicit version (e.g., 1.2.0)"
        echo "  --tag-only - Only create tag, don't bump version"
        exit 1
    fi

    if [[ "$bump_type" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        new_version="$bump_type"
    else
        new_version=$(bump_version "$current_version" "$bump_type")
    fi

    log_info "New version: $new_version"

    if [[ "$tag_only" == false ]]; then
        # Run validation first
        run_validation

        # Update version files
        update_project_version "$new_version"
        update_changelog "$new_version"

        # Commit changes
        log_info "Committing version bump..."
        cd "$PROJECT_ROOT"
        git add project.godot docs/CHANGELOG.md
        git commit -m "[chore] release v$new_version"
        log_success "Committed version bump"
    fi

    # Create annotated tag
    log_info "Creating git tag v$new_version..."
    cd "$PROJECT_ROOT"
    git tag -a "v$new_version" -m "v$new_version - Release"
    log_success "Tagged v$new_version"

    echo
    log_success "Release preparation complete!"
    echo
    echo "Next steps:"
    echo "  1. Push to GitHub:  git push origin main --tags"
    echo "  2. CI will build, create GitHub Release, and deploy to itch.io"
    echo
    echo "To push now:"
    echo "  git push origin main --tags"
}

main "$@"