#!/usr/bin/env python3
"""
Rename tags and release notes for easy-cash project.
Removes the suffix from tags (e.g., v1.0.1-Fetch -> v1.0.1)
and renames corresponding release note files.

Usage:
    python3 scripts/rename_tags.py <github_token>

Example:
    python3 scripts/rename_tags.py ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxx
"""

import sys
import requests
from pathlib import Path

# Configuration
OWNER = "SufiyanAasim"
REPO = "easy-cash"

# Mapping of old tags to new tags
TAG_MAPPING = {
    "v1.0.1-Fetch": "v1.0.1",
    "v1.0.2-Decode": "v1.0.2",
    "v1.0.3-Execute": "v1.0.3",
}

# Mapping of old release note files to new ones
RELEASE_NOTES_MAPPING = {
    "docs/releases/v1.0.1-Fetch.md": "docs/releases/v1.0.1.md",
    "docs/releases/v1.0.2-Decode.md": "docs/releases/v1.0.2.md",
    "docs/releases/v1.0.3-Execute.md": "docs/releases/v1.0.3.md",
}

def get_headers(token):
    """Return headers for GitHub API requests."""
    return {
        "Authorization": f"token {token}",
        "Accept": "application/vnd.github.v3+json",
    }

def get_tag_commit(token, old_tag):
    """Get the commit SHA for a tag."""
    url = f"https://api.github.com/repos/{OWNER}/{REPO}/git/refs/tags/{old_tag}"
    response = requests.get(url, headers=get_headers(token))
    if response.status_code != 200:
        print(f"❌ Failed to fetch tag {old_tag}: {response.json()}")
        return None
    return response.json()["object"]["sha"]

def delete_tag(token, tag_name):
    """Delete a tag."""
    url = f"https://api.github.com/repos/{OWNER}/{REPO}/git/refs/tags/{tag_name}"
    response = requests.delete(url, headers=get_headers(token))
    if response.status_code == 204:
        print(f"✅ Deleted tag: {tag_name}")
        return True
    else:
        print(f"❌ Failed to delete tag {tag_name}: {response.json()}")
        return False

def create_tag(token, new_tag, commit_sha, message):
    """Create a new annotated tag."""
    url = f"https://api.github.com/repos/{OWNER}/{REPO}/git/tags"
    
    # First create the tag object
    data = {
        "tag": new_tag,
        "sha": commit_sha,
        "message": message,
        "type": "commit",
        "tagger": {
            "name": "GitHub Actions",
            "email": "noreply@github.com",
        }
    }
    
    response = requests.post(url, json=data, headers=get_headers(token))
    if response.status_code != 201:
        print(f"❌ Failed to create tag object {new_tag}: {response.json()}")
        return False
    
    tag_sha = response.json()["sha"]
    
    # Now create the reference
    url = f"https://api.github.com/repos/{OWNER}/{REPO}/git/refs"
    data = {
        "ref": f"refs/tags/{new_tag}",
        "sha": tag_sha,
    }
    
    response = requests.post(url, json=data, headers=get_headers(token))
    if response.status_code == 201:
        print(f"✅ Created tag: {new_tag}")
        return True
    else:
        print(f"❌ Failed to create tag ref {new_tag}: {response.json()}")
        return False

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 scripts/rename_tags.py <github_token>")
        sys.exit(1)
    
    token = sys.argv[1]
    
    print("=" * 60)
    print("EASY CASH — Tag Renaming Script")
    print("=" * 60)
    print(f"Repository: {OWNER}/{REPO}")
    print(f"Tags to rename: {len(TAG_MAPPING)}")
    print()
    
    # Step 1: Get commit SHAs for all old tags
    print("Step 1: Fetching commit SHAs...")
    print("-" * 60)
    
    commits = {}
    for old_tag in TAG_MAPPING.keys():
        commit_sha = get_tag_commit(token, old_tag)
        if commit_sha:
            commits[old_tag] = commit_sha
        else:
            print(f"⚠️  Skipping {old_tag} — could not fetch commit SHA")
    
    print()
    
    # Step 2: Delete old tags
    print("Step 2: Deleting old tags...")
    print("-" * 60)
    
    for old_tag in commits.keys():
        delete_tag(token, old_tag)
    
    print()
    
    # Step 3: Create new tags
    print("Step 3: Creating new tags...")
    print("-" * 60)
    
    for old_tag, new_tag in TAG_MAPPING.items():
        if old_tag in commits:
            # Extract the codename from the old tag
            codename = old_tag.split("-")[1] if "-" in old_tag else ""
            message = f"Release {new_tag}" + (f" ({codename})" if codename else "")
            create_tag(token, new_tag, commits[old_tag], message)
    
    print()
    print("=" * 60)
    print("✅ Tag renaming complete!")
    print("=" * 60)
    print()
    print("Next steps:")
    print("1. Rename release note files locally:")
    for old_file, new_file in RELEASE_NOTES_MAPPING.items():
        print(f"   mv {old_file} {new_file}")
    print()
    print("2. Update references in documentation:")
    print("   - README.md")
    print("   - CHANGELOG.md")
    print()
    print("3. Commit and push:")
    print("   git add .")
    print("   git commit -m 'chore: rename tags and release notes'")
    print("   git push origin main")
    print("   git push --tags")

if __name__ == "__main__":
    main()
