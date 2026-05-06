# Solana Anchor Best Practices for TraceRace

Reference for working on `programs/trace_race/`. Load when working on smart contract.

## Anchor version

Use Anchor 0.30.x. Verify in `Anchor.toml` and `Cargo.toml`.

## Account constraints

### Init pattern

```rust
#[derive(Accounts)]
pub struct InitTournament<'info> {
    #[account(
        init,
        payer = admin,
        space = 8 + Tournament::INIT_SPACE,
        seeds = [b"tournament", admin.key().as_ref()],
        bump
    )]
    pub tournament: Account<'info, Tournament>,
    
    #[account(mut)]
    pub admin: Signer<'info>,
    
    pub system_program: Program<'info, System>,
}
```

### Mutable access

```rust
#[account(
    mut,
    seeds = [b"tournament", admin.key().as_ref()],
    bump = tournament.bump
)]
pub tournament: Account<'info, Tournament>,
```

### Authorization

```rust
#[account(
    mut,
    has_one = admin @ TraceRaceError::Unauthorized
)]
pub tournament: Account<'info, Tournament>,
```

## State accounts

### Use `InitSpace` derive

```rust
use anchor_lang::prelude::*;

#[account]
#[derive(InitSpace)]
pub struct Tournament {
    pub admin: Pubkey,           // 32
    pub prize_pool: u64,         // 8
    pub end_timestamp: i64,      // 8
    pub bump: u8,                // 1
    #[max_len(9)]
    pub winners: Vec<Pubkey>,    // 4 + (32 * 9) = 292
}
```

`8 + Tournament::INIT_SPACE` calculates space automatically including discriminator.

### Score entry pattern

```rust
#[account]
#[derive(InitSpace)]
pub struct ScoreEntry {
    pub player: Pubkey,
    pub tournament: Pubkey,
    pub best_score: u64,
    pub replay_hash: [u8; 32],
    pub submitted_at: i64,
    pub bump: u8,
}
```

PDA seeds: `["score", tournament.key().as_ref(), player.key().as_ref()]`

## Error handling

### Custom errors in `errors.rs`

```rust
use anchor_lang::prelude::*;

#[error_code]
pub enum TraceRaceError {
    #[msg("Tournament has ended")]
    TournamentEnded,
    
    #[msg("Score must be greater than zero")]
    InvalidScore,
    
    #[msg("Unauthorized: only admin can finalize")]
    Unauthorized,
    
    #[msg("Tournament not yet ended")]
    TournamentStillActive,
}
```

### Use `require!` macro

```rust
require!(
    Clock::get()?.unix_timestamp < tournament.end_timestamp,
    TraceRaceError::TournamentEnded
);

require!(score > 0, TraceRaceError::InvalidScore);
```

## Security checklist

Before deploying any instruction:

- [ ] All `Account<>` types validate ownership via seeds or has_one
- [ ] All `mut` accounts justified
- [ ] All Signer requirements correct
- [ ] PDA bumps validated, not regenerated unnecessarily
- [ ] No arithmetic without overflow checks (use `checked_add`, `checked_mul`)
- [ ] Time-based checks use `Clock::get()?.unix_timestamp`
- [ ] No reentrancy in CPI calls (rare in Solana but be aware)

## Testing pattern

### Anchor test setup

```typescript
import * as anchor from "@coral-xyz/anchor";
import { Program } from "@coral-xyz/anchor";
import { TraceRace } from "../target/types/trace_race";
import { expect } from "chai";

describe("trace_race", () => {
  const provider = anchor.AnchorProvider.env();
  anchor.setProvider(provider);

  const program = anchor.workspace.TraceRace as Program<TraceRace>;

  it("initializes tournament", async () => {
    const [tournamentPda] = anchor.web3.PublicKey.findProgramAddressSync(
      [Buffer.from("tournament"), provider.wallet.publicKey.toBuffer()],
      program.programId
    );

    await program.methods
      .initTournament(
        new anchor.BN(1_000_000_000), // 1 SOL prize pool
        new anchor.BN(Date.now() / 1000 + 3600) // ends in 1h
      )
      .accounts({
        tournament: tournamentPda,
        admin: provider.wallet.publicKey,
      })
      .rpc();

    const tournament = await program.account.tournament.fetch(tournamentPda);
    expect(tournament.prizePool.toNumber()).to.equal(1_000_000_000);
  });
});
```

### Test before deploying

```bash
# Local test (fastest)
anchor test --skip-deploy

# Devnet test (slower, requires deploy)
anchor test --provider.cluster devnet
```

## Frontend integration

### Type-safe program access

```typescript
import { Program, AnchorProvider, web3 } from "@coral-xyz/anchor";
import idl from "@/lib/anchor/idl.json";
import type { TraceRace } from "@/lib/anchor/types";

export function getProgram(provider: AnchorProvider): Program<TraceRace> {
  return new Program(idl as any, provider) as Program<TraceRace>;
}
```

### PDA derivation (must match program)

```typescript
export function getTournamentPda(admin: web3.PublicKey, programId: web3.PublicKey) {
  return web3.PublicKey.findProgramAddressSync(
    [Buffer.from("tournament"), admin.toBuffer()],
    programId
  );
}

export function getScoreEntryPda(
  tournament: web3.PublicKey,
  player: web3.PublicKey,
  programId: web3.PublicKey
) {
  return web3.PublicKey.findProgramAddressSync(
    [Buffer.from("score"), tournament.toBuffer(), player.toBuffer()],
    programId
  );
}
```

## Common gotchas

1. **Anchor version mismatch:** ensure `Cargo.toml`, `package.json`, and CLI versions match
2. **IDL out of sync:** after every program change, regenerate IDL and copy to frontend
3. **Account ordering:** Anchor accounts must match struct order exactly
4. **i64 vs u64:** timestamps are i64, amounts are u64
5. **Discriminator:** every account starts with 8 bytes, account for it in space calc
6. **Rent exemption:** account size determines rent, calculate carefully
