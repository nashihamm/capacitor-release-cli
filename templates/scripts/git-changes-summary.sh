#!/bin/bash

# Git Changes Summary Script
# Extract changes from git history for documentation

DAYS=${1:-2}  # Default 2 days

echo "📊 Git Changes Summary (Last $DAYS days)"
echo "========================================"
echo ""

# Check if there are commits
COMMIT_COUNT=$(git log --since="$DAYS days ago" --oneline --no-merges 2>/dev/null | wc -l | tr -d ' ')
if [ "$COMMIT_COUNT" -eq 0 ]; then
    echo "⚠️  No commits found in last $DAYS days"
    echo ""
    echo "💡 Try increasing the days: ./scripts/git-changes-summary.sh 7"
    exit 0
fi

# Commits
echo "📝 Commits:"
git log --since="$DAYS days ago" --pretty=format:"%h - %s (%an, %ar)" --no-merges
echo ""
echo ""

# Files changed
echo "📁 Files Changed:"
git diff --name-status HEAD@{$DAYS.days.ago} HEAD | head -20
echo ""

# Statistics
echo "📊 Statistics:"
echo "Total commits: $(git log --since="$DAYS days ago" --oneline --no-merges | wc -l | tr -d ' ')"
echo "Files changed: $(git diff --name-only HEAD@{$DAYS.days.ago} HEAD | wc -l | tr -d ' ')"
echo "Insertions: $(git diff --shortstat HEAD@{$DAYS.days.ago} HEAD | grep -oE '[0-9]+ insertion' | grep -oE '[0-9]+')"
echo "Deletions: $(git diff --shortstat HEAD@{$DAYS.days.ago} HEAD | grep -oE '[0-9]+ deletion' | grep -oE '[0-9]+')"
echo ""

# Contributors
echo "👥 Contributors:"
git log --since="$DAYS days ago" --pretty=format:"%an" --no-merges | sort | uniq -c | sort -rn
echo ""
echo ""

# Most changed files
echo "🔥 Most Changed Files:"
git log --since="$DAYS days ago" --name-only --pretty=format: --no-merges | sort | uniq -c | sort -rn | head -10
echo ""

echo ""
echo "💡 Tip: Use this info to fill out release notes!"
echo "📖 See: release-notes/TEMPLATE.md"
