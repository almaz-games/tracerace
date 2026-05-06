# TraceRace by Almaz Games

> Solana Frontier Hackathon 2026 submission

[Demo](https://tracerace.almazgames.com) · [Video](#) · [Pitch Deck](#)

## What is this?

TraceRace is a skill-based on-chain racing game built on Solana. Trace the track with precision and speed, submit your score on-chain, compete in tournaments where the top 9 win prizes from a shared pool.

This is the first game from **Almaz Games**, an emerging publisher building infrastructure for sustainable Web3 gaming.

## The problem we solve

Web3 gaming has a sustainability crisis. Indie developers can't fund prize pools. Players reject pay-to-win mechanics. Tokens speculation kills game design.

We're building infrastructure that funds itself through gameplay revenue, not token launches.

## How it works

1. **Connect your wallet** — Phantom, Solflare, or any Solana wallet
2. **Trace the track** — practice unlimited times for free
3. **Submit your best score** — small entry fee feeds the prize pool
4. **Top 9 win** — F1-style point distribution at tournament close

## Tech stack

- **Solana + Anchor** for smart contract
- **Next.js 14 + TypeScript** for frontend
- **Solana Wallet Adapter** for wallet integration
- **Tailwind + shadcn/ui** for design
- **Helius RPC** for chain interaction
- **Vercel** for hosting

## Architecture

See `docs/ARCHITECTURE.md` for detailed diagrams and decisions.

Key choices:
- **Solana** for sub-cent fees and gaming-friendly throughput
- **Anchor** for type safety + IDL generation
- **PDAs** for tournament and score state

## About Almaz Games

Almaz Games is building the infrastructure layer for Web3 gaming. Our roadmap:

- **Q2 2026:** TraceRace launches (this submission)
- **Q3 2026:** 3 additional games sharing infrastructure
- **Q4 2026:** SDK release for third-party developers
- **2027:** Token-based treasury enabling cross-game prize pools

## Roadmap (post-hackathon)

- Mobile-optimized UI
- Multiple tournament formats (daily, weekly, sponsored)
- Compressed NFT cosmetic prizes
- Replay sharing as Farcaster Frames / Lens posts
- SDK extraction for other indie devs

## Setup local

### Prerequisites

- Node.js 20+
- pnpm
- Rust + Solana CLI
- Anchor 0.30.x

### Install

```bash
git clone https://github.com/almaz-games/tracerace.git
cd tracerace
pnpm install
```

### Build contract

```bash
anchor build
anchor test
```

### Run frontend

```bash
cd app
cp .env.example .env.local
# Edit .env.local with your RPC URL
pnpm dev
```

Visit http://localhost:3000

### Deploy to Devnet

```bash
anchor deploy --provider.cluster devnet
```

See `docs/DEPLOYMENT.md` for full deployment guide.

## Project structure

```
tracerace/
├── programs/trace_race/    # Anchor smart contract
├── tests/                  # Anchor tests
├── app/                    # Next.js frontend
├── docs/                   # Architecture, mechanics, deployment
├── scripts/                # Deploy and admin scripts
└── .claude/                # Claude Code config (agents, skills, commands)
```

## Contact

- **Website:** [almazgames.com](https://almazgames.com)
- **Twitter:** [@almazgames](https://twitter.com/almazgames)
- **Email:** david@almazgames.com

## License

MIT — See `LICENSE`

---

Built with Claude Code Opus 4.7. Solo dev sprint, May 2026.
