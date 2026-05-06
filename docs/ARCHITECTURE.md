# Architecture

## High-level overview

```
┌─────────────────────────────────────────────────────────┐
│                  TraceRace System                        │
│                                                           │
│  ┌─────────────┐         ┌──────────────────────┐       │
│  │   Browser   │◄───────►│  Next.js (Vercel)    │       │
│  │  (Player)   │         │  - Game canvas       │       │
│  └──────┬──────┘         │  - Wallet adapter    │       │
│         │                │  - Leaderboard UI    │       │
│         │                └──────────┬───────────┘       │
│         │                           │                    │
│         │                           ▼                    │
│         │                ┌──────────────────────┐       │
│         │                │   Helius RPC         │       │
│         │                │   (Solana Devnet)    │       │
│         │                └──────────┬───────────┘       │
│         │                           │                    │
│         ▼                           ▼                    │
│  ┌─────────────┐         ┌──────────────────────┐       │
│  │   Wallet    │◄───────►│  Solana Network      │       │
│  │  (Phantom,  │  signs  │                      │       │
│  │   Solflare) │         │  ┌────────────────┐  │       │
│  └─────────────┘         │  │ TraceRace      │  │       │
│                          │  │ Anchor Program │  │       │
│                          │  │                │  │       │
│                          │  │ - Tournament   │  │       │
│                          │  │ - ScoreEntry   │  │       │
│                          │  └────────────────┘  │       │
│                          └──────────────────────┘       │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## Key architectural decisions

### Why Solana

- Sub-cent transaction fees enable meaningful per-action submissions
- 400ms block time provides responsive UX after submission
- Account model fits naturally with per-tournament, per-player state
- Compressed NFTs (cNFT) make cosmetic prizes economically viable

### Why Anchor

- Type safety in Rust catches errors at compile time
- IDL generation provides automatic frontend types
- Standard patterns (PDAs, constraints) reduce boilerplate
- Active community and tooling

### Why Next.js + App Router

- SSR/SSG for SEO and fast initial loads
- Vercel deploy is trivial and free for our scope
- App Router's React Server Components reduce client bundle
- API routes available for server-side logic if needed (not used in MVP)

### Why Solana Wallet Adapter (not custom)

- Standard across Solana ecosystem
- Supports all major wallets (Phantom, Solflare, Backpack, etc.)
- Handles edge cases (disconnect, network switch, etc.)
- Saves 2-3 days of custom implementation

## Account model

### Tournament (PDA)

```
seeds = ["tournament", admin.key()]
bump
```

Fields:
- `admin: Pubkey` — who initialized and finalizes
- `prize_pool: u64` — lamports available for distribution
- `start_timestamp: i64`
- `end_timestamp: i64`
- `is_finalized: bool`
- `winners: Vec<Pubkey>` — top 9 in order, set on finalize
- `bump: u8`

Why this design:
- 1 active tournament per admin keeps queries simple
- All data needed for leaderboard in one fetch
- Bump stored to avoid recomputation

### ScoreEntry (PDA)

```
seeds = ["score", tournament.key(), player.key()]
bump
```

Fields:
- `player: Pubkey`
- `tournament: Pubkey`
- `best_score: u64`
- `replay_hash: [u8; 32]`
- `submitted_at: i64`
- `bump: u8`

Why this design:
- 1 entry per player per tournament prevents spam
- Easy to update (overwrite if new score is better)
- Replay hash provides auditability for cheating disputes

## Instructions

### `init_tournament`
**Caller:** Admin (Almaz wallet)
**Effect:** Creates Tournament PDA, transfers prize pool from admin
**Authorization:** Anyone can call, but each admin can only have 1 active tournament

### `submit_score`
**Caller:** Player
**Args:** score, replay_hash
**Effect:** 
- Pays entry fee to tournament
- Creates or updates ScoreEntry
- Only updates if new score > existing best

### `finalize_tournament`
**Caller:** Admin
**Effect:**
- Marks tournament as finalized
- Computes top 9 from all ScoreEntries
- Stores winners in tournament account

**Authorization:** Only admin (matches `tournament.admin`)

## Frontend architecture

### Routes

- `/` — Landing with current tournament info
- `/play` — Game canvas
- `/leaderboard` — Current tournament rankings

### State layers

1. **Local component state** (useState) — UI state like modals, hover
2. **Zustand store** — Game state during play (current track, score, etc.)
3. **SWR / TanStack Query** — Server state from chain (leaderboard, tournament info)
4. **Wallet adapter context** — Wallet connection state

### Data flow: submit score

```
1. Player completes run
   └─> GameCanvas calls onComplete(score, replayData)

2. Page receives score
   └─> Computes replay_hash (SHA-256)
   └─> Shows "Submit to Leaderboard" button

3. Player clicks submit
   └─> Wallet adapter triggers transaction signature
   └─> Anchor client calls submit_score(score, hash)

4. Transaction sent to RPC
   └─> Helius forwards to Solana network
   └─> Confirmation in ~2s

5. UI updates
   └─> SWR invalidates leaderboard query
   └─> Refetch shows new ranking
   └─> If top 9, trigger wow animation
```

## Security considerations

### Smart contract
- All accounts validated via PDA seeds
- Admin-only operations check `has_one = admin`
- Time-based constraints use Solana clock
- No reentrancy concerns (no CPIs in current scope)

### Frontend
- Never trust client-side score (replay_hash provides audit trail)
- Wallet signatures required for all on-chain actions
- No user input directly to program (all validated)

### Operational
- Admin keypair stored in hardware wallet for mainnet (post-hackathon)
- Devnet keys can be in `.env.local` (gitignored)
- IDL versioned and tracked in repo

## Scaling considerations (post-hackathon)

When TraceRace grows beyond hackathon scope:

1. **Multiple tournaments** — current design supports this naturally (different admin keys)
2. **Custom branding per tournament** — add `branding: Pubkey` field pointing to metadata account
3. **Auto-distribution of prizes** — currently winners can claim manually, add cron-like service
4. **Cross-game prize pool** — would require Almaz Games meta-program
5. **Token-based scoring** — out of scope, requires legal review

## Dependencies

### Smart contract
- `anchor-lang = "0.30.1"`
- `anchor-spl = "0.30.1"` (if SPL tokens needed, currently no)

### Frontend (key only)
- `next: 14.x`
- `@solana/web3.js`
- `@coral-xyz/anchor`
- `@solana/wallet-adapter-react`
- `@solana/wallet-adapter-wallets`
- `@solana/wallet-adapter-react-ui`
- `tailwindcss`
- `framer-motion`
- `howler`
- `zustand`
- `swr`

See `package.json` for exact versions.

## Deployment

See `docs/DEPLOYMENT.md` for the full deployment guide.
