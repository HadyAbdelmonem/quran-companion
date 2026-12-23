//! Bridge API exposed to Dart via flutter_rust_bridge.
//! Thin wrappers over `quran_core` (spec §31 search, §32 scheduling).

use quran_core::{Grade, ScheduleResult};

/// Normalize a search query/index text (spec §31).
#[flutter_rust_bridge::frb(sync)]
pub fn normalize_search_text(input: String) -> String {
    quran_core::normalize_search_text(&input)
}

/// Phrase search over imlaei ayah search texts; returns matching
/// indices in Mushaf order (spec §31).
#[flutter_rust_bridge::frb(sync)]
pub fn search_phrase(query: String, ayah_search_texts: Vec<String>) -> Vec<u32> {
    quran_core::search_phrase(&query, &ayah_search_texts)
}

/// All-words search over imlaei ayah search texts (spec §31).
#[flutter_rust_bridge::frb(sync)]
pub fn search_all_words(query: String, ayah_search_texts: Vec<String>) -> Vec<u32> {
    quran_core::search_all_words(&query, &ayah_search_texts)
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BridgeGrade {
    Good,
    Hesitant,
    Forgot,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct BridgeScheduleResult {
    pub new_box: Option<u8>,
    pub next_review_day: i64,
    pub unchanged: bool,
}

/// Revision scheduling (spec §32). Dates are local day numbers.
#[flutter_rust_bridge::frb(sync)]
pub fn schedule_review(
    box_at_start_of_day: Option<u8>,
    scheduled_day: i64,
    today: i64,
    grade: BridgeGrade,
    override_early: bool,
) -> BridgeScheduleResult {
    let g = match grade {
        BridgeGrade::Good => Grade::Good,
        BridgeGrade::Hesitant => Grade::Hesitant,
        BridgeGrade::Forgot => Grade::Forgot,
    };
    let r: ScheduleResult =
        quran_core::schedule_review(box_at_start_of_day, scheduled_day, today, g, override_early);
    BridgeScheduleResult {
        new_box: r.new_box,
        next_review_day: r.next_review_day,
        unchanged: r.unchanged,
    }
}
