use axum::{extract::State, http::StatusCode, routing::get, Json, Router};
use prediction_pies::{is_valid_prediction, Pie};
use sqlx::PgPool;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let database_url = std::env::var("DATABASE_URL")?;
    let pool = PgPool::connect(&database_url).await?;

    let app = Router::new().route("/pie", get(get_pie)).with_state(pool);

    let port: u16 = std::env::var("PORT")?.parse()?;
    let listener = tokio::net::TcpListener::bind(("127.0.0.1", port)).await?;
    axum::serve(listener, app).await?;

    Ok(())
}

async fn get_pie(State(pool): State<PgPool>) -> Result<Json<Pie>, (StatusCode, String)> {
    let pie = sqlx::query_as!(
        Pie,
        "SELECT id, prediction, created_at FROM predictions ORDER BY random() LIMIT 1"
    )
    .fetch_one(&pool)
    .await
    .map_err(internal_error)?;

    if !is_valid_prediction(&pie.prediction) {
        return Err((
            StatusCode::INTERNAL_SERVER_ERROR,
            "stored prediction is blank".to_owned(),
        ));
    }

    Ok(Json(pie))
}

fn internal_error(error: sqlx::Error) -> (StatusCode, String) {
    (
        StatusCode::INTERNAL_SERVER_ERROR,
        format!("database error: {error}"),
    )
}
