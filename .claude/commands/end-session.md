---
description: Close work session properly with commit, bitacora update, and push
---

# End Session

Execute this checklist before closing VS Code:

## 1. Check current state

```bash
git status
git diff --stat
```

## 2. Decide what to do with changes

If uncommitted changes exist, ask user:
- Commit and push (most common)
- Stash for tomorrow
- Discard (rare, requires confirmation)

## 3. Commit if needed

If committing, ensure conventional format:

```bash
git add <files>
git commit -m "<type>: <description>"
```

Types: feat, fix, docs, chore, test, refactor

## 4. Update BITACORA.md

Append today's session entry:

```markdown
## Día X — [Day name] [Date]

### Hecho
- ✅ [Task 1]
- ✅ [Task 2]

### No hecho
- ❌ [What was planned but didn't happen]

### Bloqueos
- ⚠️ [Anything stuck for tomorrow]

### Mañana
- [Top priority for next session]
```

## 5. Update IDEAS_PARA_DESPUES.md if needed

Ask user: any ideas during this session that should NOT be implemented now but worth remembering?

If yes, append to `IDEAS_PARA_DESPUES.md` with category and brief description.

## 6. Push branch

```bash
git push origin <current-branch>
```

If branch is feature/bugfix/hotfix and ready for review:
- Suggest creating PR to dev via GitHub MCP
- Format: "feat: <description>" matching commit style
- Include screenshot if UI change

## 7. Final check

Confirm:
- ✅ All changes committed and pushed
- ✅ BITACORA updated
- ✅ Ideas captured (if any)
- ✅ No uncommitted local changes
- ✅ Tomorrow's priority noted

## 8. Close

Output:

```
🏁 Session closed.
Branch: <branch-name>
Commits today: <count>
Lines changed: <stat>

Tomorrow: <next priority>

Hours worked today: <ask user>
Hours remaining in budget: <calculate>

Sleep at least 6h. Aire libre 20 min antes de mañana.
```
