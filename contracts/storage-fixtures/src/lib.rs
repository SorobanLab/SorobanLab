#![no_std]

//! Storage and TTL fixture contracts for experiment pack 2.
//!
//! Demonstrates instance, persistent, and temporary storage behaviour.

use soroban_sdk::{contract, contractimpl, symbol_short, Env, Symbol};

const KEY: Symbol = symbol_short!("val");

// ---------------------------------------------------------------------------
// InstanceStorage
// ---------------------------------------------------------------------------

#[contract]
pub struct InstanceStorage;

#[contractimpl]
impl InstanceStorage {
    pub fn set(env: Env, value: u64) {
        env.storage().instance().set(&KEY, &value);
    }

    pub fn get(env: Env) -> Option<u64> {
        env.storage().instance().get(&KEY)
    }
}

// ---------------------------------------------------------------------------
// PersistentStorage
// ---------------------------------------------------------------------------

#[contract]
pub struct PersistentStorage;

#[contractimpl]
impl PersistentStorage {
    pub fn set(env: Env, value: u64) {
        env.storage().persistent().set(&KEY, &value);
    }

    pub fn get(env: Env) -> Option<u64> {
        env.storage().persistent().get(&KEY)
    }

    /// Extend the TTL of the stored value.
    pub fn extend_ttl(env: Env, threshold: u32, extend_to: u32) {
        env.storage()
            .persistent()
            .extend_ttl(&KEY, threshold, extend_to);
    }
}

// ---------------------------------------------------------------------------
// TempStorage
// ---------------------------------------------------------------------------

#[contract]
pub struct TempStorage;

#[contractimpl]
impl TempStorage {
    pub fn set(env: Env, value: u64) {
        env.storage().temporary().set(&KEY, &value);
    }

    pub fn get(env: Env) -> Option<u64> {
        env.storage().temporary().get(&KEY)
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
    fn test_instance_storage_roundtrip() {
        let env = Env::default();
        let id = env.register_contract(None, InstanceStorage);
        let client = InstanceStorageClient::new(&env, &id);

        assert_eq!(client.get(), None);
        client.set(&42u64);
        assert_eq!(client.get(), Some(42u64));
    }

    #[test]
    fn test_persistent_storage_roundtrip() {
        let env = Env::default();
        let id = env.register_contract(None, PersistentStorage);
        let client = PersistentStorageClient::new(&env, &id);

        assert_eq!(client.get(), None);
        client.set(&99u64);
        assert_eq!(client.get(), Some(99u64));
    }

    #[test]
    fn test_temp_storage_roundtrip() {
        let env = Env::default();
        let id = env.register_contract(None, TempStorage);
        let client = TempStorageClient::new(&env, &id);

        assert_eq!(client.get(), None);
        client.set(&7u64);
        assert_eq!(client.get(), Some(7u64));
    }
}
