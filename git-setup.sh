#!/usr/bin/env bash
set -euo pipefail

# 1. Install GitHub CLI if missing
if ! command -v gh >/dev/null 2>&1; then
    echo "Installing GitHub CLI..."
    sudo apt-get update
    sudo apt-get install -y gh
fi

# 2. Authenticate if necessary
if ! gh auth status >/dev/null 2>&1; then
    echo "Authenticating with GitHub..."
    gh auth login --hostname github.com --git-protocol https --web
fi

# 3. Request access to private email addresses
gh auth refresh --hostname github.com --scopes user:email

# 4. Retrieve GitHub identity
username=$(gh api user --jq '.login')
email=$(gh api user/emails \
    --jq '.[] | select(.primary == true and .verified == true) | .email')

# 5. Validate before changing Git configuration
if [[ -z "$username" || -z "$email" ]]; then
    echo "ERROR: Could not retrieve GitHub username or primary verified email."
    exit 1
fi

# 6. Configure Git globally
git config --global user.name "$username"
git config --global user.email "$email"

# 7. Configure GitHub authentication for Git operations
gh auth setup-git

echo
echo "GitHub configuration complete:"
echo "Username: $(git config --global user.name)"
echo "Email:    $(git config --global user.email)"
