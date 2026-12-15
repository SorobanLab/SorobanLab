#![no_std]

//! Authorization fixture contracts for experiment pack 1.
//!
//! These contracts are intentionally simple. They exist to be the subject of
//! reproducible experiments — not for production use.

use soroban_sdk::{contract, contractimpl, Address, Env};

// ---------------------------------------------------------------------------
// SimpleAuth — single require_auth
// ---------------------------------------------------------------------------

#[contract]
pub struct SimpleAuth;

#[contractimpl]
impl SimpleAuth {
    /// Requires auth from `caller`. Returns true on success.
    pub fn authenticated_action(env: Env, caller: Address) -> bool {
        caller.require_auth();
        let _ = env;
        true
    }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;
    use soroban_sdk::{testutils::Address as _, Env};

    #[test]
    fn test_authenticated_action_succeeds() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register_contract(None, SimpleAuth);
        let client = SimpleAuthClient::new(&env, &contract_id);

        let caller = Address::generate(&env);
        let result = client.authenticated_action(&caller);
        assert!(result);
    }
}
