use anyhow::{Context, Result};
use clap::{Args, ValueEnum};
use sha2::{Digest, Sha256};
use std::{fs, path::PathBuf};

#[derive(Args)]
pub struct HashArgs {
    /// Path to the file to hash
    pub file: PathBuf,

    /// Output format
    #[arg(long, value_enum, default_value_t = Format::Hex)]
    pub format: Format,
}

#[derive(Clone, ValueEnum)]
pub enum Format {
    Hex,
    Base64,
}

pub fn run(args: HashArgs) -> Result<()> {
    let data = fs::read(&args.file)
        .with_context(|| format!("Failed to read {}", args.file.display()))?;

    let digest = Sha256::digest(&data);
    let bytes: &[u8] = digest.as_ref();

    let output = match args.format {
        Format::Hex => hex::encode(bytes),
        Format::Base64 => base64_encode(bytes),
    };

    println!("{}", output);
    Ok(())
}

fn base64_encode(bytes: &[u8]) -> String {
    // Simple base64 without pulling in a full dependency for now.
    // Replace with the `base64` crate once added to Cargo.toml.
    use std::fmt::Write;
    const CHARS: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::new();
    for chunk in bytes.chunks(3) {
        let b0 = chunk[0] as usize;
        let b1 = if chunk.len() > 1 { chunk[1] as usize } else { 0 };
        let b2 = if chunk.len() > 2 { chunk[2] as usize } else { 0 };
        write!(out, "{}", CHARS[b0 >> 2] as char).unwrap();
        write!(out, "{}", CHARS[((b0 & 3) << 4) | (b1 >> 4)] as char).unwrap();
        if chunk.len() > 1 {
            write!(out, "{}", CHARS[((b1 & 0xf) << 2) | (b2 >> 6)] as char).unwrap();
        } else {
            out.push('=');
        }
        if chunk.len() > 2 {
            write!(out, "{}", CHARS[b2 & 0x3f] as char).unwrap();
        } else {
            out.push('=');
        }
    }
    out
}
