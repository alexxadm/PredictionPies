# Prediction Pies

A small educational API that returns a random prediction from PostgreSQL. The project
grew through labs 6–9 of the Rust Backend course: from an empty directory to a
reproducible devenv environment with CI and the `v0.1.0` tag.

## Stack

- Rust, Axum, SQLx, PostgreSQL
- Nix, devenv, direnv
- prek, convco, mdformat, shfmt, ShellCheck, rustfmt, Clippy
- SecretSpec with the `pass` provider for local secrets
- GitHub Actions for CI

## Local workflow

```sh
direnv allow
devenv up
```

`devenv up` starts PostgreSQL on a free TCP port, applies SQLx migrations, and runs the
API behind a per-clone Portless hostname. The API listens on `GET /pie` and returns JSON
with `id`, `prediction`, and `created_at`.

```sh
xh "$API_URL/pie"
```

Secrets are declared in `secretspec.toml`. Store the development password in `pass`
once:

```sh
secretspec set PGPASSWORD --profile development
secretspec check --profile development
```

The API and migration task receive `PGPASSWORD` through `secretspec run`, so it is never
written into `devenv.nix`.

## Quality checks

```sh
fmt          # format Markdown, shell, and Rust
chk          # check formatting and run ShellCheck and Clippy
cargo test --locked
prek install # install pre-commit and commit-msg hooks
```

`scripts/quality.sh` is the single source of truth for both `fmt` and `chk`.

## Database backups

```sh
GPG_RECIPIENT=you@example.com scripts/db-backup.sh backups/prediction_pies.sql.zst.gpg
```

The plain SQL dump is piped through `zstd` and encrypted with GPG; `backups/` is ignored
by Git.

## CI and SQLx offline mode

GitHub Actions runs `devenv shell -- chk` and `devenv shell -- cargo test --locked` on
every push and pull request. `SQLX_OFFLINE=true` lets the compile-time `sqlx::query_as!`
macro use the committed `.sqlx/` metadata without a running database.

After changing migrations or SQL queries, refresh the metadata with a running
development database:

```sh
cargo sqlx prepare -- --all-targets
```
