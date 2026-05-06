---
description: Create a new feature branch following TraceRace conventions
---

# New Feature Branch

## 1. Verify state

```bash
git status
```

If there are uncommitted changes, ask user: commit or stash first?

## 2. Sync dev branch

```bash
git checkout dev
git pull origin dev
```

## 3. Get feature info from user

Ask:
1. What's the feature name? (will become `feature/<name>` in kebab-case)
2. Is this `feature`, `bugfix`, or `hotfix`?
3. Brief description (1 sentence) for `BITACORA.md`

## 4. Validate name

Branch name rules:
- kebab-case only: `feature/contract-init-tournament` ✅
- No spaces, no underscores
- Descriptive but concise (3-6 words)
- Reject if: too generic ("update", "fix", "wip"), contains personal names, has timestamps

## 5. Create branch

```bash
git checkout -b <type>/<name>
```

Where type is `feature`, `bugfix`, or `hotfix`.

## 6. Update BITACORA.md

Append to `BITACORA.md`:

```markdown
### [type]/[name] - [date]
- Started: [time]
- Goal: [user description]
- Status: in progress
```

## 7. Confirm setup

Output:

```
✅ Branch created: <type>/<name>
✅ BITACORA updated
✅ Ready to work

Reminder: 
- Conventional commits (feat:, fix:, etc.)
- Push to PR against dev when done, never main directly
- If stuck 30 min, invoke specialized sub-agent
```

## Notes

- For `hotfix/*`, the base branch can be `main` if it's a production emergency
- For `feature/*` and `bugfix/*`, always base on `dev`
