#!/bin/sh

# Configures personal GitHub credentials for this repo only.
# Work credentials (SSH / global keychain) are not changed.

set -euo pipefail

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
CREDENTIALS_FILE="$REPO_ROOT/.git/personal-github-credentials"

cd "$REPO_ROOT"

git config --local credential.helper "store --file $CREDENTIALS_FILE"
git config --local credential.useHttpPath true
git remote set-url origin https://github.com/krishanp-1986/Cafe-Finder.git

printf "GitHub username [krishanp-1986]: "
read -r GITHUB_USER
GITHUB_USER="${GITHUB_USER:-krishanp-1986}"

printf "GitHub Personal Access Token (input hidden): "
stty -echo
read -r GITHUB_TOKEN
stty echo
printf "\n"

if [ -z "$GITHUB_TOKEN" ]; then
  echo "Error: token cannot be empty." >&2
  exit 1
fi

umask 077
printf 'https://%s:%s@github.com/krishanp-1986/Design-System.git\n' \
  "$GITHUB_USER" "$GITHUB_TOKEN" > "$CREDENTIALS_FILE"
chmod 600 "$CREDENTIALS_FILE"

echo "Saved credentials to .git/personal-github-credentials (repo-local, not committed)."
echo "Remote: $(git remote get-url origin)"
echo ""
echo "Optional — use a personal email for commits in this repo only:"
echo "  git config --local user.email you@example.com"
echo ""
echo "Test with: git push -u origin main"
