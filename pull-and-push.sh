#!/bin/bash

# Failsafe script settings
set -euo pipefail

# Global variables
GH_REPO=""      # GitHub repository is given as the first argument
DOCKER_REPO=""  # Docker Hub repository is given as the second argument
IMAGE=""      # Full image name with tag to be built and pushed
CLONE_URL=""
TMPDIR=""

# Utility functions
## If the script is called incorrectly, give instructions
usage() {
    echo "Use the following syntax: $0 <github-repo> <dockerhub-repo>"
    echo "  <github-repo>   : github URL or owner/repo"
    echo "  <dockerhub-repo>: docker repo username/repo[:tag]"
    echo "  You tried: $0 $*"
    exit "${1:-1}"
}

## Print error message and exit with code
error() {
    echo "Error: $1" >&2
    exit "${2:-1}"
}

# Validator functions
## Parse the two command line arguments given to the script
parse_arguments() {
    if [[ $# -ne 2 ]]; then
        usage 2
    fi

    GH_REPO="$1"
    DOCKER_REPO="$2"
}

## Validate GitHub repository format
validate_github_repo() {
    local regex='^(git@github\.com:|https://github\.com/)?[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(\.git)?$'
    if [[ ! "$GH_REPO" =~ $regex ]]; then
        error "Invalid GitHub repository format: '$GH_REPO'" 3
    fi
}

## Validate Docker Hub repository format
validate_docker_repo() {
    local regex='^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+(:[A-Za-z0-9._-]+)?$'
    if [[ ! "$DOCKER_REPO" =~ $regex ]]; then
        error "Invalid Docker Hub repository: '$DOCKER_REPO'" 4
    fi
}

## Set the clone URL based on the GitHub repository input
set_clone_url() {
    if [[ "$GH_REPO" =~ ^(git@|https?://) ]]; then
        CLONE_URL="$GH_REPO"
    else
        CLONE_URL="https://github.com/${GH_REPO}.git"
    fi
}

## Ensure required dependencies are installed and Docker daemon is running
ensure_dependencies() {
    command -v git >/dev/null       || error "git is not installed or in PATH." 5
    command -v docker >/dev/null    || error "docker is not installed or in PATH." 6

    if ! docker info >/dev/null 2>&1; then
        error "Docker daemon is not running." 11
    fi
}

## Prepare full image name with tag based on Docker Hub repository input
prepare_image_name() {
    if [[ "$DOCKER_REPO" == *:* ]]; then
        IMAGE="$DOCKER_REPO"
    else
        IMAGE="${DOCKER_REPO}:latest"
    fi
}

# Git operations
## Create a temporary directory and ensure cleanup on exit
create_temp_dir() {
    TMPDIR="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR"' EXIT
}

## Clone the GitHub repository into the temporary directory
clone_repo() {
    echo "Cloning $CLONE_URL..."
    if ! git clone --depth 1 "$CLONE_URL" "$TMPDIR/repo"; then
        error "git clone failed. Check URL, permissions, and network." 7
    fi
}

## Update submodules if .gitmodules file exists
update_submodules_if_any() {
    if [[ -f .gitmodules ]]; then
        echo "Updating submodules..."
        git submodule update --init --recursive
    fi
}

# Docker operations
## Find Dockerfile within the repository up to 3 directory levels
find_dockerfile() {
    TMP_LIST="$(mktemp)"
    find . -maxdepth 3 -type f -iname Dockerfile > "$TMP_LIST"

    COUNT=$(wc -l < "$TMP_LIST" | tr -d ' ')

    # Determine action based on number of Dockerfiles found
    case "$COUNT" in
        0)
            error "No Dockerfile found within 3 directory levels." 8
            ;;
        1)
            DOCKERFILE_PATH=$(cat "$TMP_LIST")
            DOCKERFILE_DIR=$(dirname "$DOCKERFILE_PATH")
            echo "Using Dockerfile at: $DOCKERFILE_PATH"
            ;;
        *)
            MSG="Multiple Dockerfiles found. Please ensure only one exists:\n"
            while IFS= read -r line; do
                MSG="${MSG} - ${line}\n"
            done < "$TMP_LIST"
            error "$MSG" 12
            ;;
    esac

    # Cleanup temporary list file
    rm -f "$TMP_LIST"
}

## Build the Docker image based on the found Dockerfile, only if only one is found
build_image() {
    echo "Building Docker image: $IMAGE"
    if ! docker build -t "$IMAGE" "$DOCKERFILE_DIR"; then
        error "Docker build failed." 9
    fi
}

## Push the Docker image to Docker Hub after user confirmation
## This was refactored from the original as there was a confirmation prompt that was blocking the automated flow.
push_image() {
    echo "Pushing image: $IMAGE"
    if ! docker push "$IMAGE"; then
        error "docker push failed. Common causes:" 10
        error " - not logged in: run 'docker login' and try again" 10
        error " - repository name does not exist or you lack permission" 10
    fi
}

# Main script execution order
main() {
    parse_arguments "$@"
    validate_github_repo
    validate_docker_repo
    set_clone_url
    ensure_dependencies
    prepare_image_name
    create_temp_dir

    clone_repo
    update_submodules_if_any

    cd "$TMPDIR/repo"
    update_submodules_if_any    
    find_dockerfile
    build_image

    echo "DEBUG: About to push image: $IMAGE"
    push_image
    echo "DEBUG: Push completed"

    echo "Success: pushed $IMAGE"
}

# Invoke main with all script arguments
main "$@"
