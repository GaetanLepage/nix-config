{ pkgs, ... }:
{
  services = {
    postgresql = {
      enable = true;
      # postgresql_14 (the default for stateVersion 22.05) was removed in 26.11.
      # The data directory must be migrated (pg_upgrade) BEFORE deploying this.
      package = pkgs.postgresql_17;
    };
    postgresqlBackup.enable = true;
  };
}
