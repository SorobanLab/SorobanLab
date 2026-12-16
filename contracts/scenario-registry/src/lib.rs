#![no_std]

use soroban_sdk::{
    contract, contracterror, contractevent, contractimpl, contracttype, symbol_short, Address,
    BytesN, Env, Symbol,
};

// ---------------------------------------------------------------------------
// Data types
// ---------------------------------------------------------------------------

#[contracttype]
#[derive(Clone, Debug)]
pub struct ScenarioRecord {
    pub publisher: Address,
    pub scenario_id: Symbol,
    pub version: u32,
    pub manifest_hash: BytesN<32>,
    pub wasm_hash: BytesN<32>,
    pub status: Symbol,
    pub registered_at: u64,
    pub updated_at: u64,
}

#[contracterror]
#[derive(Clone, Debug, PartialEq)]
pub enum ContractError {
    AlreadyRegistered = 1,
    NotFound = 2,
    Unauthorized = 3,
    InvalidStatus = 4,
    InvalidVersion = 5,
    AlreadyInitialized = 6,
}

// ---------------------------------------------------------------------------
// Storage keys
// ---------------------------------------------------------------------------

#[contracttype]
pub enum DataKey {
    Admin,
    Record(Address, Symbol),
}

// ---------------------------------------------------------------------------
// Status symbols
// ---------------------------------------------------------------------------

/// Contract version, exposed on-chain via `get_version`.
pub const VERSION: u32 = 1;

const STATUS_ACTIVE: Symbol = symbol_short!("active");
const STATUS_DEPRECATED: Symbol = symbol_short!("deprecat");
const STATUS_DRAFT: Symbol = symbol_short!("draft");

fn is_valid_status(status: &Symbol) -> bool {
    status == &STATUS_ACTIVE || status == &STATUS_DEPRECATED || status == &STATUS_DRAFT
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

#[contractevent]
pub struct RegisterEvent {
    pub publisher: Address,
    pub scenario_id: Symbol,
    pub version: u32,
    pub manifest_hash: BytesN<32>,
    pub wasm_hash: BytesN<32>,
}

#[contractevent]
pub struct UpdateEvent {
    pub publisher: Address,
    pub scenario_id: Symbol,
    pub version: u32,
    pub manifest_hash: BytesN<32>,
    pub wasm_hash: BytesN<32>,
}

#[contractevent]
pub struct UpdateStatusEvent {
    pub publisher: Address,
    pub scenario_id: Symbol,
    pub status: Symbol,
}

// ---------------------------------------------------------------------------
// Contract
// ---------------------------------------------------------------------------

#[contract]
pub struct ScenarioRegistry;

#[contractimpl]
impl ScenarioRegistry {
    /// One-time initialisation. Sets the contract admin.
    pub fn initialize(env: Env, admin: Address) -> Result<(), ContractError> {
        if env.storage().instance().has(&DataKey::Admin) {
            return Err(ContractError::AlreadyInitialized);
        }
        admin.require_auth();
        env.storage().instance().set(&DataKey::Admin, &admin);
        Ok(())
    }

    /// Register a new scenario. The invoker becomes the publisher.
    pub fn register(
        env: Env,
        publisher: Address,
        scenario_id: Symbol,
        version: u32,
        manifest_hash: BytesN<32>,
        wasm_hash: BytesN<32>,
    ) -> Result<(), ContractError> {
        publisher.require_auth();

        if version != 1 {
            return Err(ContractError::InvalidVersion);
        }

        let key = DataKey::Record(publisher.clone(), scenario_id.clone());
        if env.storage().persistent().has(&key) {
            return Err(ContractError::AlreadyRegistered);
        }

        let now = env.ledger().timestamp();
        let record = ScenarioRecord {
            publisher: publisher.clone(),
            scenario_id: scenario_id.clone(),
            version,
            manifest_hash: manifest_hash.clone(),
            wasm_hash: wasm_hash.clone(),
            status: STATUS_ACTIVE,
            registered_at: now,
            updated_at: now,
        };

        env.storage().persistent().set(&key, &record);

        RegisterEvent {
            publisher,
            scenario_id,
            version,
            manifest_hash,
            wasm_hash,
        }
        .publish(&env);

        Ok(())
    }

    /// Update an existing scenario with a new version.
    pub fn update(
        env: Env,
        publisher: Address,
        scenario_id: Symbol,
        version: u32,
        manifest_hash: BytesN<32>,
        wasm_hash: BytesN<32>,
    ) -> Result<(), ContractError> {
        publisher.require_auth();

        let key = DataKey::Record(publisher.clone(), scenario_id.clone());
        let mut record: ScenarioRecord = env
            .storage()
            .persistent()
            .get(&key)
            .ok_or(ContractError::NotFound)?;

        if version <= record.version {
            return Err(ContractError::InvalidVersion);
        }

        record.version = version;
        record.manifest_hash = manifest_hash.clone();
        record.wasm_hash = wasm_hash.clone();
        record.updated_at = env.ledger().timestamp();

        env.storage().persistent().set(&key, &record);

        UpdateEvent {
            publisher,
            scenario_id,
            version,
            manifest_hash,
            wasm_hash,
        }
        .publish(&env);

        Ok(())
    }

    /// Update the status of an existing scenario.
    pub fn update_status(
        env: Env,
        publisher: Address,
        scenario_id: Symbol,
        status: Symbol,
    ) -> Result<(), ContractError> {
        publisher.require_auth();

        if !is_valid_status(&status) {
            return Err(ContractError::InvalidStatus);
        }

        let key = DataKey::Record(publisher.clone(), scenario_id.clone());
        let mut record: ScenarioRecord = env
            .storage()
            .persistent()
            .get(&key)
            .ok_or(ContractError::NotFound)?;

        record.status = status.clone();
        record.updated_at = env.ledger().timestamp();

        env.storage().persistent().set(&key, &record);

        UpdateStatusEvent {
            publisher,
            scenario_id,
            status,
        }
        .publish(&env);

        Ok(())
    }

    /// Read a scenario record.
    pub fn get(
        env: Env,
        publisher: Address,
        scenario_id: Symbol,
    ) -> Result<ScenarioRecord, ContractError> {
        let key = DataKey::Record(publisher, scenario_id);
        env.storage()
            .persistent()
            .get(&key)
            .ok_or(ContractError::NotFound)
    }

    /// Read just the status of a scenario.
    pub fn get_status(
        env: Env,
        publisher: Address,
        scenario_id: Symbol,
    ) -> Result<Symbol, ContractError> {
        let key = DataKey::Record(publisher, scenario_id);
        let record: ScenarioRecord = env
            .storage()
            .persistent()
            .get(&key)
            .ok_or(ContractError::NotFound)?;
        Ok(record.status)
    }

    /// Return the contract version so callers can check compatibility
    /// on-chain without reading the WASM.
    pub fn get_version(_env: Env) -> u32 {
        VERSION
    }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

#[cfg(test)]
mod tests {
    use super::*;
    use soroban_sdk::{testutils::Address as _, Env};

    fn make_hash(env: &Env, seed: u8) -> BytesN<32> {
        BytesN::from_array(env, &[seed; 32])
    }

    #[test]
    fn test_register_and_get() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let manifest_hash = make_hash(&env, 1);
        let wasm_hash = make_hash(&env, 2);

        client.register(&publisher, &scenario_id, &1u32, &manifest_hash, &wasm_hash);

        let record = client.get(&publisher, &scenario_id);
        assert_eq!(record.publisher, publisher);
        assert_eq!(record.version, 1);
        assert_eq!(record.status, STATUS_ACTIVE);
    }

    #[test]
    fn test_register_duplicate_fails() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let h = make_hash(&env, 1);

        client.register(&publisher, &scenario_id, &1u32, &h, &h);
        let err = client
            .try_register(&publisher, &scenario_id, &1u32, &h, &h)
            .unwrap_err()
            .unwrap();
        assert_eq!(err, ContractError::AlreadyRegistered);
    }

    #[test]
    fn test_register_wrong_version_fails() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let h = make_hash(&env, 1);

        let err = client
            .try_register(&publisher, &scenario_id, &2u32, &h, &h)
            .unwrap_err()
            .unwrap();
        assert_eq!(err, ContractError::InvalidVersion);
    }

    #[test]
    fn test_update_increments_version() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let h1 = make_hash(&env, 1);
        let h2 = make_hash(&env, 2);

        client.register(&publisher, &scenario_id, &1u32, &h1, &h1);
        client.update(&publisher, &scenario_id, &2u32, &h2, &h2);

        let record = client.get(&publisher, &scenario_id);
        assert_eq!(record.version, 2);
    }

    #[test]
    fn test_update_status() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let h = make_hash(&env, 1);

        client.register(&publisher, &scenario_id, &1u32, &h, &h);
        client.update_status(&publisher, &scenario_id, &STATUS_DEPRECATED);

        let status = client.get_status(&publisher, &scenario_id);
        assert_eq!(status, STATUS_DEPRECATED);
    }

    #[test]
    fn test_update_status_invalid() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "auth_basic");
        let h = make_hash(&env, 1);

        client.register(&publisher, &scenario_id, &1u32, &h, &h);

        let bad_status = Symbol::new(&env, "unknown");
        let err = client
            .try_update_status(&publisher, &scenario_id, &bad_status)
            .unwrap_err()
            .unwrap();
        assert_eq!(err, ContractError::InvalidStatus);
    }

    #[test]
    fn test_get_version() {
        let env = Env::default();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        assert_eq!(client.get_version(), 1);
        assert_eq!(client.get_version(), VERSION);
    }

    #[test]
    fn test_get_not_found() {
        let env = Env::default();
        env.mock_all_auths();
        let contract_id = env.register(ScenarioRegistry, ());
        let client = ScenarioRegistryClient::new(&env, &contract_id);

        let publisher = Address::generate(&env);
        let scenario_id = Symbol::new(&env, "nonexistent");

        let err = client
            .try_get(&publisher, &scenario_id)
            .unwrap_err()
            .unwrap();
        assert_eq!(err, ContractError::NotFound);
    }
}
