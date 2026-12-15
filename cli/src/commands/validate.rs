use anyhow::{bail, Context, Result};
use clap::Args;
use serde::Deserialize;
use std::{fs, path::PathBuf};

#[derive(Args)]
pub struct ValidateArgs {
    /// Path to the scenario manifest JSON file
    pub manifest: PathBuf,
}

/// Minimal manifest shape — enough to validate required fields are present.
#[derive(Deserialize)]
struct Manifest {
    schema_version: String,
    scenario_id: String,
    version: u32,
    title: String,
    pack: String,
    description: String,
    toolchain: Toolchain,
    contract: ContractInfo,
    steps: Vec<serde_json::Value>,
    expected_outcomes: Vec<serde_json::Value>,
}

#[derive(Deserialize)]
struct Toolchain {
    rust: String,
    soroban_sdk: String,
    stellar_cli: String,
}

#[derive(Deserialize)]
struct ContractInfo {
    source: String,
    // wasm_hash may be empty before build
    wasm_hash: Option<String>,
}

pub fn run(args: ValidateArgs) -> Result<()> {
    let raw = fs::read_to_string(&args.manifest)
        .with_context(|| format!("Failed to read {}", args.manifest.display()))?;

    let manifest: Manifest = serde_json::from_str(&raw)
        .with_context(|| "Manifest is not valid JSON or is missing required fields")?;

    // Basic semantic checks
    if manifest.schema_version != "1" {
        bail!("Unsupported schema_version: {}", manifest.schema_version);
    }
    if manifest.scenario_id.is_empty() {
        bail!("scenario_id must not be empty");
    }
    if manifest.version < 1 {
        bail!("version must be >= 1");
    }
    if manifest.description.len() < 20 {
        bail!("description is too short (minimum 20 characters)");
    }
    if manifest.steps.is_empty() {
        bail!("steps must contain at least one entry");
    }
    if manifest.expected_outcomes.is_empty() {
        bail!("expected_outcomes must contain at least one entry");
    }
    if manifest.contract.source.is_empty() {
        bail!("contract.source must not be empty");
    }

    println!("✓ Manifest is valid: {}", args.manifest.display());
    Ok(())
}
