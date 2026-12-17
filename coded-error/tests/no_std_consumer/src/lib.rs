//! A `#![no_std]` library that derives `CodedError` and reads its catalog.
#![no_std]

extern crate alloc;

use alloc::vec::Vec;
use coded_error::{CodeCatalog, CodeEntry, CodedError};
use core::fmt;

#[derive(Debug, CodedError)]
#[coded(namespace = "app.lamp")]
pub enum LampError {
    #[coded(code = "dark", class = Logical)]
    Dark,
    #[coded(code = "broken", class = Infrastructure)]
    Broken,
}

impl fmt::Display for LampError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str("lamp")
    }
}

impl core::error::Error for LampError {}

pub fn catalog() -> Vec<CodeEntry> {
    LampError::codes()
}
