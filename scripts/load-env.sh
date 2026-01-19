#!/bin/bash
# Load environment variables from .env file
# Usage: source scripts/load-env.sh

ENV_FILE="$(dirname "$0")/../.env"

if [ -f "$ENV_FILE" ]; then
    echo "Loading environment variables from .env..."
    
    # Export variables from .env file
    set -a
    source "$ENV_FILE"
    set +a
    
    echo "✓ Environment variables loaded"
    
    # Check if OpenAI API key is set
    if [ -n "$OPENAI_API_KEY" ] && [ "$OPENAI_API_KEY" != "sk-your-openai-api-key-here" ]; then
        echo "✓ OPENAI_API_KEY is set"
    else
        echo "⚠ OPENAI_API_KEY not configured in .env"
    fi
else
    echo "⚠ No .env file found at: $ENV_FILE"
    echo "  Copy .env.example to .env and add your API key:"
    echo "  cp .env.example .env"
    echo "  # Then edit .env with your actual API key"
fi
