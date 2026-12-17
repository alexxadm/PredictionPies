{ config, pkgs, ... }:

{
  packages = [
    pkgs.git
    pkgs.sqlx-cli
    pkgs.xh
  ];

  languages.rust.enable = true;

  services.postgres = {
    enable = true;
    initialDatabases = [
      { name = "prediction_pies"; }
    ];
  };

  env = {
    DATABASE_URL = "postgresql:///prediction_pies?host=${config.env.PGHOST}";
    APP_ADDR = "127.0.0.1:3000";
  };

  processes.api = {
    exec = "cargo run";
    after = [ "app:migrate" ];
  };

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };
}
