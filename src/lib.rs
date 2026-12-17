use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::FromRow;
use uuid::Uuid;

#[derive(Debug, Serialize, FromRow)]
pub struct Pie {
    pub id: Uuid,
    pub prediction: String,
    pub created_at: DateTime<Utc>,
}

/// A prediction must contain at least one non-whitespace character.
pub fn is_valid_prediction(text: &str) -> bool {
    !text.trim().is_empty()
}

#[cfg(test)]
mod tests {
    use super::is_valid_prediction;

    #[test]
    fn rejects_blank_prediction() {
        assert!(!is_valid_prediction("   "));
        assert!(is_valid_prediction("Удача рядом"));
    }
}
