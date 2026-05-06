use anchor_lang::prelude::*;

declare_id!("2dRT8rL9S7F4seNrjAcQ1HsYQyxBnyCgyZtR7hb6GvBu");

#[program]
pub mod trace_race {
    use super::*;

    pub fn initialize(ctx: Context<Initialize>) -> Result<()> {
        msg!("Greetings from: {:?}", ctx.program_id);
        Ok(())
    }
}

#[derive(Accounts)]
pub struct Initialize {}
