# Tag Migration Guide

## Objective
Rename tags from `v1.0.X-Codename` format to `v1.0.X` format while preserving commits.

## Tags to Migrate
- `v1.0.1-Fetch` → `v1.0.1`
- `v1.0.2-Decode` → `v1.0.2`
- `v1.0.3-Execute` → `v1.0.3`

## Steps

### Step 1: Clone the repo locally (or navigate to existing clone)
```bash
cd easy-cash
git fetch origin --tags
```

### Step 2: Create new tags pointing to the same commits
```bash
# Get the commit SHA for each old tag and create new tag
git tag v1.0.1 v1.0.1-Fetch
git tag v1.0.2 v1.0.2-Decode
git tag v1.0.3 v1.0.3-Execute
```

### Step 3: Push new tags to GitHub
```bash
git push origin v1.0.1 v1.0.2 v1.0.3
```

### Step 4: Delete old tags locally
```bash
git tag -d v1.0.1-Fetch v1.0.2-Decode v1.0.3-Execute
```

### Step 5: Delete old tags from GitHub
```bash
git push origin --delete v1.0.1-Fetch v1.0.2-Decode v1.0.3-Execute
```

### Step 6: Verify
```bash
git tag -l
# Should show: v1.0.1, v1.0.2, v1.0.3
```

## Verification on GitHub
1. Go to https://github.com/SufiyanAasim/easy-cash/tags
2. Confirm old tags are removed
3. Confirm new tags point to correct commits

Done! ✅
