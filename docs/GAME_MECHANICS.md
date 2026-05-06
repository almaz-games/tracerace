# Game Mechanics

Canonical reference for TraceRace gameplay logic. See also `.claude/skills/tracerace-game-rules.md` for the same content as a Claude Code skill.

## Core gameplay

Player traces a predefined path with cursor or touch. Score combines precision and speed.

## Scoring formula

```
score = max(0, 10000 - error_penalty - time_penalty)

where:
  error_penalty = errors * 100
  time_penalty = time_ms / 10
  errors = count of frames where cursor was outside path tolerance
```

## Display

Players see:
```
PRECISION:  92%
TIME:       12.4s
SCORE:      9,247
```

Internal formula not visible to player.

## Tracks

5 hardcoded tracks in `app/src/lib/game/tracks.ts`. Difficulty progression: easy → medium → hard.

Each track has:
- Path (array of points)
- Tolerance width (in pixels)
- Difficulty label

## Tournament structure

- Duration: 7 days
- Entry fee: 0.01 SOL
- Initial prize pool: 0.5 SOL (Almaz contribution)
- Prize pool grows with submissions
- Top 9 win F1-style points (25, 18, 15, 12, 10, 8, 6, 4, 2)
- Prize distribution proportional to points

## Out of scope (sprint)

- Multiplayer
- Daily track variations
- Modifiers (gravity, restrictions)
- Cosmetic NFTs
- Token economics
- Cross-chain features
