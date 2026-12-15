#![no_std]

//! Cross-contract call fixture contracts for experiment pack 3.
//!
//! Target — a simple contract meant to be called by Caller.
//! Caller — invokes Target by contract ID.

use soroban_sdk::{contract, contractimpl, contracttype, Address, BytesN, Env};

// ---------------------------------------------------------------------------
// Target contract
// ---------------------------------------------------------------------------

#[contract]
pub struct Target;

#[contractimpl]
impl Target {
    /// Returns the sum of a and b. Used to verify the call succeeded.
    pub fn add(_env: Env, a: u64, b: u64) -> u64 {
        a + b
    }
}

// ---------------------------------------------------------------------------
// Caller contract
// ---------------------------------------------------------------------------

#[contracttype]
pub struct CallArgs {
    pub target_id: BytesN<32>,
    pub a: u64,
    pub b: u64,
}

#[contract]
pub struct Caller;

#[contractimpl]
impl Caller {
    /// Invokes Target::add on the contract at `target_id`.
    pub fn call_target(env: Env, target_id: BytesN<32>, a: u64, b: u64) -> u64 {
        let target: Address = Address::from_contract_id(&target_id);
        env.invoke_contract::<u64>(
            &target,
            &soroban_sdk::symbol_short!("add"),
            soroban_sdk::vec![&env, a.into(), b.into()],
        )
    }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;
    use soroban_sdk::Env;

    #[test]
    fn test_target_add() {
        let env = Env::default();
        let id = env.register_contract(None, Target);
        let client = TargetClient::new(&env, &id);
        assert_eq!(client.add(&3u64, &4u64), 7u64);
    }
}
