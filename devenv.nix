{ config, pkgs, ... }:

{
  packages = [
    pkgs.git
    pkgs.sqlx-cli
  ];

  languages.rust.enable = true;

  services.postgres = {
    enable = true;
    initialDatabases = [
      { name = "prediction_pies"; }
    ];
  };

  env.DATABASE_URL = "postgresql:///prediction_pies?host=${config.env.PGHOST}";
}
