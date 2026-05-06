# Deployment

## Devnet

### Current deployment

- **Program ID:** [TBD - update after first deploy]
- **Cluster:** Devnet
- **Last deploy:** [TBD]
- **Anchor version:** 0.30.1

### Deploy command

Use `/deploy-devnet` slash command in Claude Code for the full sequence.

Manual:
```bash
anchor build
anchor deploy --provider.cluster devnet
```

## Frontend (Vercel)

### Production
- **Branch:** `main`
- **URL:** https://tracerace.almazgames.com

### Preview
- **Branch:** `dev`
- **URL:** auto-generated `*.vercel.app` per commit

### Environment variables

Required in Vercel:

```
NEXT_PUBLIC_PROGRAM_ID=
NEXT_PUBLIC_RPC_URL=
NEXT_PUBLIC_NETWORK=devnet
```

## Mainnet (post-hackathon)

Mainnet deploy is OUT OF SCOPE for the sprint. Will be evaluated post-validation.

When ready:
1. Audit contract (informal, with Claude or community)
2. Deploy with hardware wallet authority
3. Initialize first mainnet tournament
4. Update DNS to point to mainnet build
