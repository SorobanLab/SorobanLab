use anyhow::Result;
use clap::Args;
use std::path::PathBuf;

#[derive(Args)]
pub struct RegisterArgs {
    /// Path to the scenario manifest JSON file
    pub manifest: PathBuf,

    /// Stellar network to use (e.g. testnet)
    #[arg(long, env = "STELLAR_NETWORK", default_value = "testnet")]
    pub network: String,

    /// Source account name or address (passed to Stellar CLI)
    #[arg(long, env = "STELLAR_SOURCE_ACCOUNT")]
    pub source_account: String,

    /// Registry contract ID
    #[arg(long, env = "REGISTRY_CONTRACT_ID")]
    pub registry_contract_id: String,
}

pub async fn run(args: RegisterArgs) -> Result<()> {
    // TODO: implement full register flow
    // 1. validate manifest
    // 2. hash manifest file
    // 3. hash WASM artifact
    // 4. invoke registry contract via Stellar CLI
    println!(
        "register: {} on {} (not yet implemented)",
        args.manifest.display(),
        args.network
    );
    Ok(())
}
