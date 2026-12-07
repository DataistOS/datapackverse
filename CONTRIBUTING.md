# Contributing to Datapackverse

Thank you for contributing to **Datapackverse**, the Single Source of Truth (SSOT) for the Dataist ecosystem[cite: 1].

## Workflow

1. **Fork & Branch:** Create a feature or fix branch from `heuristic`.
2. **Update Registry:** If adding or modifying tools in `assets/tools.json`, keep each JSON object on a single line and run:
   ```bash
   python3 script/generate_checklist.py