# Workspace Chat Tool — usage

This workspace includes example agent definitions and a small validation script.

Files added:
- `agents/read-only.agent.md` — read-only chat assistant example.
- `agents/edit-capable.agent.md` — edit-capable assistant example.
- `scripts/validate_agents.ps1` — PowerShell validator for agent frontmatter.

Run the validator locally (PowerShell):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\validate_agents.ps1"
```

Notes:
- The validator performs a basic YAML frontmatter check. It is not a full YAML parser,
  but is sufficient to catch missing keys and absent frontmatter blocks.
- If you want a stricter check, install Python and PyYAML or extend the script.
