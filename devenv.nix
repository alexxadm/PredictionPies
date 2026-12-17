{ config, pkgs, ... }:

let
  instanceId = builtins.substring 0 12 (
    builtins.hashString "sha256" config.devenv.root
  );
  apiHostname = "api.prediction-pies-${instanceId}.localhost";
in
{
  packages = with pkgs; [
    git
    sqlx-cli
    xh
    prek
    convco
    mdformat
    shfmt
    shellcheck
    zstd
    gnupg
  ];

  languages.rust.enable = true;

  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1";
    port = 5432;
    initialDatabases = [
      {
        name = "prediction_pies";
        user = "pies";
        pass = "pies";
      }
    ];
  };

  process.proxy.enable = true;

  env = {
    DATABASE_URL = "postgresql://pies:pies@127.0.0.1:${toString config.env.PGPORT}/prediction_pies";
    API_URL = "http://${apiHostname}";
  };

  processes.api = {
    exec = "cargo run";
    after = [ "app:migrate" ];
    proxy.hostname = apiHostname;
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
  };

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };

  scripts.fmt.exec = "bash ${config.devenv.root}/scripts/quality.sh fmt";
  scripts.chk.exec = "bash ${config.devenv.root}/scripts/quality.sh chk";
}
