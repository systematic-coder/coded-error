//! The core crate builds in a `#![no_std]` library that uses the derive.

use std::path::Path;
use std::process::Command;

#[test]
fn a_no_std_library_can_derive_coded_error() {
    let fixture = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/no_std_consumer");
    let target = Path::new(env!("CARGO_TARGET_TMPDIR")).join("no_std_consumer");
    let output = Command::new(env!("CARGO"))
        .args(["check", "--locked", "--color", "never", "--manifest-path"])
        .arg(fixture.join("Cargo.toml"))
        .env("CARGO_TARGET_DIR", &target)
        .output()
        .unwrap_or_else(|error| panic!("cannot run cargo: {error}"));
    let stderr = String::from_utf8_lossy(&output.stderr);
    assert!(output.status.success(), "{stderr}");
}
