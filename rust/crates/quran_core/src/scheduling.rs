//! Revision scheduling, spec §32.
//!
//! Intervals in days for boxes 0..=5. The scheduler is a pure function
//! of the box and scheduled date at the start of the local day, the
//! worst grade of that day, today's date, and the override choice.
//! Dates are integer local day numbers supplied by the caller.

/// Review intervals in days, indexed by box (0..=5).
pub const INTERVALS_DAYS: [i64; 6] = [1, 3, 7, 14, 30, 60];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Grade {
    Good,
    Hesitant,
    Forgot,
}

/// Worst of several grades in one day: forgot > hesitant > good (§32).
pub fn worst_grade(grades: &[Grade]) -> Option<Grade> {
    if grades.contains(&Grade::Forgot) {
        Some(Grade::Forgot)
    } else if grades.contains(&Grade::Hesitant) {
        Some(Grade::Hesitant)
    } else if grades.contains(&Grade::Good) {
        Some(Grade::Good)
    } else {
        None
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ScheduleResult {
    /// New box 0..=5. `None` only when input was new + early good with
    /// no override, meaning "still new, unchanged".
    pub new_box: Option<u8>,
    /// Next review local day number.
    pub next_review_day: i64,
    /// True when nothing changed (early good without override).
    pub unchanged: bool,
}

/// Schedule one review.
///
/// - `box_at_start_of_day`: `None` = new target, else 0..=5.
/// - `scheduled_day`: the next_review date at start of day (for a new
///   target, pass `today`).
/// - `today`: today's local day number.
/// - `override_early`: user chose to let an early `good` count.
pub fn schedule_review(
    box_at_start_of_day: Option<u8>,
    scheduled_day: i64,
    today: i64,
    grade: Grade,
    override_early: bool,
) -> ScheduleResult {
    let early = today < scheduled_day;
    // A corrupt stored box must never panic indexing (Cycle 1).
    let box_at_start_of_day = box_at_start_of_day.map(|b| b.min(5));
    match (box_at_start_of_day, grade) {
        // New target. Early `good` changes nothing, also when new (§32).
        (None, Grade::Good) if early && !override_early => ScheduleResult {
            new_box: None,
            next_review_day: scheduled_day,
            unchanged: true,
        },
        (None, Grade::Good) => ScheduleResult {
            new_box: Some(1),
            next_review_day: today.saturating_add(INTERVALS_DAYS[1]),
            unchanged: false,
        },
        (None, _) => ScheduleResult {
            new_box: Some(0),
            next_review_day: today.saturating_add(INTERVALS_DAYS[0]),
            unchanged: false,
        },
        (Some(_b), Grade::Forgot) => ScheduleResult {
            // Forgot always drops to box 0, early or not (§32).
            new_box: Some(0),
            next_review_day: today.saturating_add(INTERVALS_DAYS[0]),
            unchanged: false,
        },
        (Some(b), Grade::Good) => {
            if early && !override_early {
                ScheduleResult {
                    new_box: Some(b),
                    next_review_day: scheduled_day,
                    unchanged: true,
                }
            } else {
                let nb = (b + 1).min(5);
                ScheduleResult {
                    new_box: Some(nb),
                    next_review_day: today.saturating_add(INTERVALS_DAYS[nb as usize]),
                    unchanged: false,
                }
            }
        }
        (Some(b), Grade::Hesitant) => {
            let candidate = today.saturating_add(INTERVALS_DAYS[b as usize]);
            ScheduleResult {
                new_box: Some(b),
                // Early hesitant never moves the date later (§32).
                next_review_day: if early {
                    scheduled_day.min(candidate)
                } else {
                    candidate
                },
                unchanged: false,
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mm_01_new_target() {
        let r = schedule_review(None, 100, 100, Grade::Good, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(1), 103));
        let r = schedule_review(None, 100, 100, Grade::Forgot, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(0), 101));
        let r = schedule_review(None, 100, 100, Grade::Hesitant, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(0), 101));
        // Cycle 1: new + early good changes nothing without override.
        let r = schedule_review(None, 110, 100, Grade::Good, false);
        assert!(r.unchanged && r.new_box.is_none() && r.next_review_day == 110);
        let r = schedule_review(None, 110, 100, Grade::Good, true);
        assert_eq!((r.new_box, r.next_review_day), (Some(1), 103));
        // Corrupt box clamps instead of panicking.
        let r = schedule_review(Some(99), 100, 100, Grade::Hesitant, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(5), 160));
        let r = schedule_review(Some(255), 100, 100, Grade::Good, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(5), 160));
    }

    #[test]
    fn mm_01_due_reviews() {
        let r = schedule_review(Some(2), 100, 100, Grade::Good, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(3), 114));
        let r = schedule_review(Some(5), 100, 100, Grade::Good, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(5), 160));
        let r = schedule_review(Some(3), 100, 100, Grade::Hesitant, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(3), 114));
        let r = schedule_review(Some(4), 100, 100, Grade::Forgot, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(0), 101));
    }

    #[test]
    fn mm_01_same_day_worst_grade_wins() {
        // good then forgot on one day ends in box 0; forgot then good too.
        assert_eq!(
            worst_grade(&[Grade::Good, Grade::Forgot]),
            Some(Grade::Forgot)
        );
        assert_eq!(
            worst_grade(&[Grade::Forgot, Grade::Good]),
            Some(Grade::Forgot)
        );
        let g = worst_grade(&[Grade::Good, Grade::Forgot]).unwrap();
        let r = schedule_review(Some(3), 100, 100, g, false);
        assert_eq!(r.new_box, Some(0));
    }

    #[test]
    fn mm_01_full_matrix_all_boxes_and_grades() {
        // Every box 0..=5 x grade, due exactly today (§32 table).
        for b in 0..=5u8 {
            let good = schedule_review(Some(b), 100, 100, Grade::Good, false);
            let nb = (b + 1).min(5);
            assert_eq!(good.new_box, Some(nb), "good box {b}");
            assert_eq!(good.next_review_day, 100 + INTERVALS_DAYS[nb as usize]);
            assert!(!good.unchanged);
            let hes = schedule_review(Some(b), 100, 100, Grade::Hesitant, false);
            assert_eq!(hes.new_box, Some(b), "hesitant box {b}");
            assert_eq!(hes.next_review_day, 100 + INTERVALS_DAYS[b as usize]);
            let forgot = schedule_review(Some(b), 100, 100, Grade::Forgot, false);
            assert_eq!((forgot.new_box, forgot.next_review_day), (Some(0), 101));
            // Overdue behaves like due (intervals from today).
            let late = schedule_review(Some(b), 90, 100, Grade::Good, false);
            assert_eq!(late.next_review_day, good.next_review_day);
            // Early matrix for every box.
            let eg = schedule_review(Some(b), 110, 100, Grade::Good, false);
            assert!(eg.unchanged && eg.new_box == Some(b) && eg.next_review_day == 110);
            let eo = schedule_review(Some(b), 110, 100, Grade::Good, true);
            assert_eq!(eo.new_box, Some(nb));
            assert_eq!(eo.next_review_day, 100 + INTERVALS_DAYS[nb as usize]);
            let eh = schedule_review(Some(b), 110, 100, Grade::Hesitant, false);
            assert_eq!(eh.new_box, Some(b));
            assert_eq!(
                eh.next_review_day,
                110.min(100 + INTERVALS_DAYS[b as usize]),
                "early hesitant never later, box {b}"
            );
            let ef = schedule_review(Some(b), 110, 100, Grade::Forgot, false);
            assert_eq!((ef.new_box, ef.next_review_day), (Some(0), 101));
        }
        // Worst-grade combinations, both orders, all pairs/triples.
        for grades in [
            vec![Grade::Good, Grade::Hesitant],
            vec![Grade::Hesitant, Grade::Good],
            vec![Grade::Hesitant, Grade::Forgot],
            vec![Grade::Forgot, Grade::Hesitant],
            vec![Grade::Good, Grade::Hesitant, Grade::Forgot],
            vec![Grade::Forgot, Grade::Hesitant, Grade::Good],
        ] {
            let expected = if grades.contains(&Grade::Forgot) {
                Grade::Forgot
            } else {
                Grade::Hesitant
            };
            assert_eq!(worst_grade(&grades), Some(expected));
        }
        assert_eq!(worst_grade(&[]), None);
        // Deterministic: same inputs, same output.
        assert_eq!(
            schedule_review(Some(2), 100, 105, Grade::Hesitant, false),
            schedule_review(Some(2), 100, 105, Grade::Hesitant, false)
        );
    }

    #[test]
    fn mm_01_early_reviews() {
        // Early forgot -> box 0.
        let r = schedule_review(Some(3), 110, 100, Grade::Forgot, false);
        assert_eq!((r.new_box, r.next_review_day), (Some(0), 101));
        // Early good changes nothing without override.
        let r = schedule_review(Some(3), 110, 100, Grade::Good, false);
        assert!(r.unchanged);
        assert_eq!((r.new_box, r.next_review_day), (Some(3), 110));
        // Early good with override advances.
        let r = schedule_review(Some(3), 110, 100, Grade::Good, true);
        assert_eq!((r.new_box, r.next_review_day), (Some(4), 130));
        // Early hesitant never moves the date later.
        let r = schedule_review(Some(0), 110, 100, Grade::Hesitant, false);
        assert_eq!(r.next_review_day, 101); // min(110, 100+1)
        let r = schedule_review(Some(5), 110, 100, Grade::Hesitant, false);
        assert_eq!(r.next_review_day, 110); // min(110, 100+60)
    }
    #[test]
    fn cycle2_property_bounds_and_monotonic() {
        // Box always in 0..=5 (or None), worse grade never later,
        // extreme day numbers saturate instead of panicking.
        for b in [None, Some(0), Some(3), Some(5), Some(99), Some(255)] {
            let good = schedule_review(b, 100, 100, Grade::Good, false);
            let hes = schedule_review(b, 100, 100, Grade::Hesitant, false);
            let forgot = schedule_review(b, 100, 100, Grade::Forgot, false);
            for r in [good, hes, forgot] {
                if let Some(nb) = r.new_box {
                    assert!(nb <= 5);
                }
            }
            assert!(forgot.next_review_day <= hes.next_review_day);
            assert!(hes.next_review_day <= good.next_review_day);
        }
        let r = schedule_review(Some(5), i64::MAX, i64::MAX, Grade::Good, false);
        assert_eq!(r.next_review_day, i64::MAX);
        let r = schedule_review(None, i64::MIN, i64::MIN, Grade::Forgot, false);
        assert_eq!(r.next_review_day, i64::MIN + 1);
    }
}
