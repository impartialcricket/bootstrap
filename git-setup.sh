#!/usr/bin/env bash
set -euo pipefail

# Install GitHub CLI if required
if ! command -v gh >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y gh
fi

# Temporary GitHub authentication storage
export GH_CONFIG_DIR
GH_CONFIG_DIR=$(mktemp -d)
chmod 700 "$GH_CONFIG_DIR"

cleanup() {
    rm -rf -- "$GH_CONFIG_DIR"
}
trap cleanup EXIT

# Authenticate once, including private email scope
gh auth login \
    --hostname github.com \
    --git-protocol https \
    --scopes user:email \
    --web

# Retrieve identity
username=$(gh api user --jq '.login')

email=$(gh api user/emails \
    --jq '.[] | select(.primary == true and .verified == true) | .email')

if [[ -z "$username" || -z "$email" ]]; then
    echo "ERROR: Could not retrieve GitHub identity."
    exit 1
fi

# Persist Git identity, not authentication credentials
git config --global user.name "$username"
git config --global user.email "$email"

echo
echo "Git identity configured:"
git config --global --get user.name
git config --global --get user.email

echo "Temporary GitHub authentication will now be removed."
