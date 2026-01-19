#!/bin/bash
# Quick setup script for pushing Charger AI Evals to GitHub

set -e

echo "🚀 Charger AI Evaluation System - GitHub Setup"
echo "=============================================="
echo ""

# Check if we're in the right directory
if [ ! -f "README.md" ] || [ ! -d "config" ]; then
    echo "❌ Error: Please run this script from the evals/ directory"
    exit 1
fi

echo "📝 Step 1: Initialize Git Repository"
echo "-----------------------------------"

# Check if we're already in a git repo
if git rev-parse --git-dir > /dev/null 2>&1; then
    echo "✓ Git repository already initialized"
else
    echo "Initializing git repository in evals/ folder..."
    git init
    echo "✓ Git repository initialized"
fi

echo ""
echo "📋 Step 2: Check .gitignore"
echo "-----------------------------------"
if [ -f ".gitignore" ]; then
    echo "✓ .gitignore exists"
else
    echo "⚠ Warning: .gitignore not found"
    echo "  Create one to exclude .env and reports/"
fi

echo ""
echo "📦 Step 3: Stage Evaluation Files"
echo "-----------------------------------"
# Stage all files in the evals directory (current directory)
git add .
echo "✓ Files staged"

echo ""
echo "📊 Files to be committed:"
git status --short | grep "^A" | head -20
TOTAL_FILES=$(git status --short | grep "^A" | wc -l)
echo ""
echo "Total: $TOTAL_FILES files"

echo ""
echo "💾 Step 4: Create Initial Commit"
echo "-----------------------------------"
read -p "Create initial commit? (y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    git commit -m "Initial commit: Charger AI Evaluation System

- Complete evaluation framework with Promptfoo
- 3-layer validation (syntax, schema, semantic)
- 31 test cases (60/25/15 distribution)
- Golden file ground truth validation
- CI/CD with GitHub Actions
- Comprehensive documentation
- All tests passing at 100%

Co-Authored-By: Warp <agent@warp.dev>"
    
    echo "✓ Initial commit created"
else
    echo "⏭  Skipping commit"
fi

echo ""
echo "🌐 Step 5: Connect to GitHub"
echo "-----------------------------------"
echo ""
echo "Next steps:"
echo ""
echo "1. Create a new repository on GitHub:"
echo "   https://github.com/new"
echo ""
echo "2. Repository settings:"
echo "   - Name: charger-ai-evals (or your preferred name)"
echo "   - Description: Automated quality evaluation for Charger AI"
echo "   - Visibility: Private (recommended)"
echo "   - ❌ DO NOT initialize with README, license, or .gitignore"
echo ""
echo "3. After creating the repository, run these commands:"
echo ""
echo "   # Add your GitHub repository as remote"
echo "   git remote add origin https://github.com/YOUR_USERNAME/REPO_NAME.git"
echo ""
echo "   # Push to GitHub"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "4. Add GitHub Secret (CRITICAL):"
echo "   - Go to: Settings → Secrets and variables → Actions"
echo "   - Click: New repository secret"
echo "   - Name: OPENAI_API_KEY"
echo "   - Value: Your OpenAI API key (sk-...)"
echo ""
echo "5. Verify workflow:"
echo "   - Go to: Actions tab"
echo "   - Click: Charger AI Quality Check"
echo "   - Click: Run workflow"
echo ""
echo "✅ Setup complete! Ready to push to GitHub."
echo ""
echo "📚 For detailed instructions, see: evals/CI_CD_SETUP_GUIDE.md"
