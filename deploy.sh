#!/bin/bash

# --- Configuration ---
PACKAGE_FILE="package.json"

# --- Pre-flight Checks ---

# 1. Ensure the script stops on the first error
set -e

# 2. Check for uncommitted changes on the current branch
if [[ -n $(git status -s) ]]; then
  echo "🚨 ERROR: You have uncommitted changes. Please commit or stash them before running the deployment script."
  exit 1
fi

echo "🚀 Starting automated deployment process..."

# 3. Get the current version and remember current branch
CURRENT_VERSION=$(node -p "require('./$PACKAGE_FILE').version")
TAG_NAME="deployment-$CURRENT_VERSION"
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

echo "Current version: $CURRENT_VERSION. Tag name will be: $TAG_NAME"
echo "Current branch: $CURRENT_BRANCH"

# --- Step 1: Create Deployment Files ---
echo "1. Creating deployment with LICENSE, README.rst, atlas, and package.json..."

# Create a temporary index for the tag
GIT_INDEX_FILE=.git/deployment-index git read-tree --empty

# Add only the 4 required files to the temporary index
GIT_INDEX_FILE=.git/deployment-index git add LICENSE README.rst atlas "$PACKAGE_FILE"

# --- Step 2: Create Tree Object ---
echo "2. Creating git tree object..."
TREE=$(GIT_INDEX_FILE=.git/deployment-index git write-tree)

# --- Step 3: Create Commit Object ---
echo "3. Creating commit object..."
COMMIT=$(git commit-tree "$TREE" -m "Deployment release: $CURRENT_VERSION")

# --- Step 4: Create and Push Tag ---
echo "4. Creating tag $TAG_NAME..."
git tag -f "$TAG_NAME" "$COMMIT"

echo "5. Pushing tag to origin..."
git push origin "$TAG_NAME" --force

# --- Step 5: Cleanup ---
echo "6. Cleaning up..."
rm -f .git/deployment-index

echo "✅ Deployment completed successfully!"
echo "   Tag: $TAG_NAME"
echo "   Contains: LICENSE, README.rst, atlas, package.json"
