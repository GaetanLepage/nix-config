{
  # Reports the seeding of Mistral releases to Seedstral (internal swarm dashboard).
  # The reporter only sends torrents matching Seedstral's release list.
  flake.modules.nixos.seedstral-reporter =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.seedstral-reporter;
    in
    {
      options.services.seedstral-reporter = {
        enable = lib.mkEnableOption "Seedstral swarm telemetry reporter";

        name = lib.mkOption {
          type = lib.types.str;
          default = config.networking.hostName;
          description = "Seedbox name shown on the leaderboard.";
        };

        url = lib.mkOption {
          type = lib.types.str;
          default = "https://ea127e67-seedstral-production-3fbdc95a-16ce-4532-b77f--ee5bb498.apps.mistral.run";
        };

        client = lib.mkOption {
          type = lib.types.enum [
            "qbittorrent"
            "transmission"
            "deluge"
            "aria2"
          ];
        };

        clientUrl = lib.mkOption {
          type = lib.types.str;
        };

        clientUser = lib.mkOption {
          type = lib.types.str;
          default = "";
        };

        linkMbps = lib.mkOption {
          type = lib.types.int;
          default = 1000;
          description = "Advertised uplink capacity.";
        };

        environmentFile = lib.mkOption {
          type = lib.types.path;
          description = ''
            Must define `MISTRAL_API_KEY` (from Main Org -> Main workspace) and, if the client
            needs one, `SEEDSTRAL_CLIENT_PASS`.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        systemd.services.seedstral-reporter = {
          description = "Seedstral swarm telemetry reporter";
          wantedBy = [ "multi-user.target" ];
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];

          path = [
            pkgs.curl
            pkgs.python3
          ];

          # The script is internal Mistral code: fetch it at start instead of vendoring it in
          # this public repo.
          script = ''
            curl -fsSL -H "X-Api-Key: $MISTRAL_API_KEY" \
              -o "$RUNTIME_DIRECTORY/reporter.py" \
              ${lib.escapeShellArg "${cfg.url}/api/v1/reporter-script"}

            exec python3 -u "$RUNTIME_DIRECTORY/reporter.py" \
              --name ${lib.escapeShellArg cfg.name} \
              --url ${lib.escapeShellArg cfg.url} \
              --client ${cfg.client} \
              --client-url ${lib.escapeShellArg cfg.clientUrl} \
              --client-user ${lib.escapeShellArg cfg.clientUser} \
              --client-pass "''${SEEDSTRAL_CLIENT_PASS:-}" \
              --link-mbps ${toString cfg.linkMbps}
          '';

          serviceConfig = {
            DynamicUser = true;
            RuntimeDirectory = "seedstral-reporter";
            EnvironmentFile = cfg.environmentFile;
            Restart = "always";
            RestartSec = 30;
          };
        };
      };
    };
}
