# TraceRace Game Rules (Canonical)

This is the source of truth for game mechanics. Always reference this before implementing or modifying gameplay logic.

## Core gameplay loop

1. Player visits site (free, no wallet required)
2. Player sees current tournament with track preview
3. Player can practice unlimited (free, no submission)
4. To compete: connect wallet → play → submit score on-chain
5. Submission costs 0.01 SOL (entry fee, goes to prize pool)
6. Tournament ends at predefined timestamp
7. Top 9 win prizes distributed F1-style

## Scoring

### Formula

```
score = base_score - error_penalty - time_penalty

base_score = 10000
error_penalty = errors * 100  // each step outside the path
time_penalty = time_ms / 10  // longer is worse

final_score = max(0, score)
```

### Display

Always show clearly:

```
PRECISION:  92%       ← (1 - errors/total_steps) * 100
TIME:       12.4s     ← time_ms / 1000
SCORE:      9,247     ← computed final
```

Never show the formula. Just inputs and output.

### Tie-breaking

If two players have same score:
1. Higher precision wins
2. If same precision, lower time wins
3. If same time, earlier submission wins

## Tracks

### Definition

Each track is an array of `Point[]` defining the ideal path:

```typescript
type Point = { x: number; y: number };
type Track = {
  id: string;
  name: string;
  difficulty: 'easy' | 'medium' | 'hard';
  path: Point[];
  width: number;  // tolerance in pixels
};
```

### Sprint scope

5 hardcoded tracks in `app/src/lib/game/tracks.ts`:

1. `track-01` (easy) - simple curve
2. `track-02` (easy) - zigzag
3. `track-03` (medium) - figure 8
4. `track-04` (medium) - spiral
5. `track-05` (hard) - complex shape

### Selection

Player gets random track per session. Tournament uses same seed for fairness within a day (all players play the same track on a given day).

## Submission flow

```
1. Player completes a run
2. Frontend computes score locally
3. Player sees final score + "Submit to Leaderboard" button
4. Click submit → wallet signs transaction
5. Transaction calls submit_score(score, replay_hash)
6. Wait for confirmation (~2s on Solana)
7. Leaderboard refreshes
8. If entered top 9 → wow moment animation
```

## Prize distribution (F1 system)

After tournament ends, top 9 receive:

| Position | Points |
|----------|--------|
| 1st | 25 |
| 2nd | 18 |
| 3rd | 15 |
| 4th | 12 |
| 5th | 10 |
| 6th | 8 |
| 7th | 6 |
| 8th | 4 |
| 9th | 2 |

Prize pool distributed proportionally to points earned.

```
total_points = sum of all points distributed (= 100)
player_share = (player_points / total_points) * prize_pool
```

## Tournament structure

### Duration

For hackathon demo: 7-day tournament starting day 1 of judging.

### Entry fee

0.01 SOL per submission. Submission updates the player's best score (not creates duplicate entries).

### Prize pool

Initial: 0.5 SOL contributed by Almaz (admin) at tournament init.
Grows: 100% of entry fees go to pool.

### End condition

Time-based: tournament ends at `end_timestamp` set during init.

After end:
- No more submissions accepted
- Admin calls `finalize_tournament` instruction
- Top 9 winners locked on-chain
- Prizes can be claimed by winners (or distributed automatically, TBD based on scope)

## Anti-cheat (minimum viable)

### What we do
- Rate limit: max 10 submissions per wallet per hour (via Supabase or program logic)
- Replay hash on-chain: SHA-256 of replay data, can be challenged later
- Outlier detection: scores > 99.5th percentile flagged for review

### What we do NOT do (out of scope for sprint)
- Full server-side replay simulation
- Statistical pattern analysis
- Automated banning

Trust model: replay hash creates auditability. Cheaters can be identified post-tournament if needed.

## What's NOT in the game (explicit non-features)

- ❌ Multiplayer head-to-head
- ❌ Real-time competition
- ❌ Tokens or token economics
- ❌ Cosmetic NFTs (cut from scope, may add post-hackathon)
- ❌ Track variants per day
- ❌ Modifiers (gravity, restrictions)
- ❌ Difficulty progression within a tournament
- ❌ Player profiles or social features
- ❌ Cross-chain features
- ❌ Anti-cheat sophisticado

Anything not listed here is OUT OF SCOPE for the sprint.
