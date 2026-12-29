#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Configuration
# Hosting: Firebase Hosting (project dish-452018, see .firebaserc / firebase.json)
# Custom domain: simon.otalkie.com (CNAME -> dish-452018.web.app)
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

# Detect OS - important for correctly handling sed
OS="$(uname)"

# Check if the Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Error: firebase command not found. Install it with: npm install -g firebase-tools"
    echo "   Then sign in once with: firebase login"
    exit 1 # Exit if firebase is not found
fi

# 1. Sync with GitHub (Pull, Commit & Push updates)
echo "🔄 Syncing with GitHub..."
if command -v git &> /dev/null && [ -d .git ]; then
    # Pull latest changes BEFORE making local commits to avoid conflicts
    echo "⬇️ Pulling latest changes..."
    # --autostash saves local changes, pulls, then restores them
    git pull --rebase --autostash

    # Update README timestamp
    TIMESTAMP=$(date -u '+%Y-%m-%d %H:%M:%S UTC')

    # Handle sed differences between macOS (Darwin) and Linux/Windows (Git Bash)
    if [[ "$OS" == "Darwin" ]]; then
        sed -i '' "s/\*\*Last Updated:\*\* .*/\*\*Last Updated:\*\* $TIMESTAMP/" "$DIR/README.md"
    else
        sed -i "s/\*\*Last Updated:\*\* .*/\*\*Last Updated:\*\* $TIMESTAMP/" "$DIR/README.md"
    fi

    git add .
    # Commit only if there are staged changes
    if ! git diff --cached --quiet; then
        git commit -m "Deploy update: $(date '+%Y-%m-%d %H:%M:%S')"
    fi

    echo "⬆️ Pushing to GitHub..."
    git push
    echo "✅ GitHub sync complete!"
fi

# 2. Deploy to Firebase Hosting
# firebase.json controls what gets uploaded (public "." minus the ignore list).
echo "🚀 Deploying simon.otalkie.com to Firebase Hosting..."
firebase deploy --only hosting

echo "✅ Deployment complete!"

# Final message
echo "🎉 Deployment process completed."
echo "  - Website URL: https://simon.otalkie.com"
echo "  - Firebase Hosting: https://dish-452018.web.app"
