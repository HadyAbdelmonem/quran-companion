//! Deterministic core logic for Quran Companion.
//!
//! - Search normalization and matching: spec §31. Operates only on the
//!   derived imlaei search text; canonical display text is never touched.
//! - Revision scheduling: spec §32. Pure function over integer local
//!   days (days since an arbitrary epoch chosen by the caller, who maps
//!   local dates `YYYY-MM-DD` to day numbers). No clock, no I/O.

pub mod scheduling;
pub mod search;

pub use scheduling::{schedule_review, worst_grade, Grade, ScheduleResult, INTERVALS_DAYS};
pub use search::{normalize_search_text, search_all_words, search_phrase, word_matches};
