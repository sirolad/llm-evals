#!/usr/bin/env python3
"""
Mock Charger AI provider for testing
Returns the golden file content as if it were real AI output
"""
import json
import os

def call_api(prompt, options=None, context=None):
    """
    Mock API call that returns golden file content.
    This simulates what Charger AI would return.
    """
    # Read the golden file
    golden_file = os.path.join(os.path.dirname(__file__), '..', 'golden', 'button-basic-001.json')
    
    with open(golden_file, 'r') as f:
        golden_content = f.read()
    
    # Return the JSON string directly
    return {
        'output': golden_content
    }
