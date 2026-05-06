---
description: Deploy Anchor program to Solana Devnet with full verification
---

# Deploy to Devnet

Execute this sequence step by step:

## 1. Pre-flight checks

```bash
# Verify on dev branch
git status
git branch --show-current

# Verify wallet has SOL on devnet
solana balance --url devnet

# If less than 1 SOL, request airdrop
# solana airdrop 2 --url devnet
```

## 2. Build the program

```bash
anchor build
```

Verify build succeeded. Note the program ID in the output.

## 3. Sync program ID

Compare program ID from build vs `Anchor.toml` and `programs/trace_race/src/lib.rs`:

```bash
# Show current program keypair
solana address -k target/deploy/trace_race-keypair.json
```

If program ID differs:
1. Update `Anchor.toml` `[programs.devnet]` section
2. Update `declare_id!()` in `lib.rs`
3. Re-run `anchor build`

## 4. Deploy

```bash
anchor deploy --provider.cluster devnet
```

If deploy fails with "insufficient funds":
- Run `solana airdrop 2 --url devnet`
- Retry deploy

If deploy fails with other errors:
- Invoke solana-debugger sub-agent

## 5. Initialize IDL on-chain

```bash
anchor idl init --filepath target/idl/trace_race.json --provider.cluster devnet <PROGRAM_ID>
```

For subsequent deploys, use:

```bash
anchor idl upgrade --filepath target/idl/trace_race.json --provider.cluster devnet <PROGRAM_ID>
```

## 6. Sync IDL to frontend

```bash
cp target/idl/trace_race.json app/src/lib/anchor/idl.json
cp target/types/trace_race.ts app/src/lib/anchor/types.ts
```

## 7. Update environment variables

Update `app/.env.local`:

```
NEXT_PUBLIC_PROGRAM_ID=<PROGRAM_ID>
NEXT_PUBLIC_RPC_URL=https://devnet.helius-rpc.com/?api-key=<KEY>
NEXT_PUBLIC_NETWORK=devnet
```

## 8. Verify deployment

```bash
solana program show <PROGRAM_ID> --url devnet
```

Verify:
- Program is "Executable: Yes"
- Authority matches expected
- Last deploy slot recent

## 9. Update documentation

- Update `docs/DEPLOYMENT.md` with:
  - New program ID
  - Deploy timestamp
  - Anchor version used
  - Any deployment notes

## 10. Commit changes

```bash
git add Anchor.toml programs/trace_race/src/lib.rs app/src/lib/anchor/idl.json app/src/lib/anchor/types.ts docs/DEPLOYMENT.md app/.env.example
git commit -m "chore: deploy to devnet [program_id: <PROGRAM_ID>]"
```

## 11. Test from frontend

Boot dev server and verify connection:

```bash
cd app && pnpm dev
```

Navigate to localhost:3000, connect wallet, verify program is callable.

## Failure modes

- **Build fails:** check Cargo.toml deps, Anchor version
- **Deploy fails (no funds):** airdrop more devnet SOL
- **Deploy fails (program too large):** check release optimization in Cargo.toml
- **Frontend can't call:** verify program ID match, IDL synced, RPC working

If stuck > 30 min, invoke solana-debugger.
