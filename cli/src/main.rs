use anyhow::Result;
use clap::{Parser, Subcommand};

mod commands;

#[derive(Parser)]
#[command(
    name = "sorobanlab",
    version,
    about = "Validate, hash, register, and verify Soroban experiment scenarios"
)]
struct Cli {
    #[command(subcommand)]
    command: Commands,
}

#[derive(Subcommand)]
enum Commands {
    /// Validate a scenario manifest against the schema
    Validate(commands::validate::ValidateArgs),
    /// Compute the SHA-256 hash of a file
    Hash(commands::hash::HashArgs),
    /// Register a scenario with the on-chain registry
    Register(commands::register::RegisterArgs),
    /// Verify a local manifest/WASM against the registry record
    Verify(commands::verify::VerifyArgs),
}

#[tokio::main]
async fn main() -> Result<()> {
    let cli = Cli::parse();

    match cli.command {
        Commands::Validate(args) => commands::validate::run(args),
        Commands::Hash(args) => commands::hash::run(args),
        Commands::Register(args) => commands::register::run(args).await,
        Commands::Verify(args) => commands::verify::run(args).await,
    }
}
