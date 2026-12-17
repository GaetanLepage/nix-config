{
  config,
  pkgs,
  primaryUser,
  ...
}:
let
  cfg = config.services.transmission;
in
{
  users.users.${primaryUser}.extraGroups = [ cfg.group ];

  services.transmission = {
    enable = true;
    package = pkgs.transmission_4;

    # Opens `peer-port` (TCP+UDP). Forward it on the router to this host.
    openPeerPorts = true;

    settings = {
      download-dir = "/srv/torrents";
      incomplete-dir-enabled = false;
      peer-port = 51413;
      port-forwarding-enabled = true;

      # Seed forever.
      ratio-limit-enabled = false;
      idle-seeding-limit-enabled = false;

      # wg0 address, so the RPC/web UI is only reachable over wireguard.
      rpc-bind-address = "10.10.10.9";
      rpc-whitelist-enabled = true;
      rpc-whitelist = "10.10.10.*";
      rpc-host-whitelist-enabled = false;

      # Exposed publicly through caddy on vps, see `modules/hosts/vps/_nixos/caddy.nix`.
      # `rpc-username` and `rpc-password` come from `credentialsFile`.
      rpc-authentication-required = true;
    };

    # JSON: {"rpc-username": "...", "rpc-password": "..."}
    credentialsFile = config.age.secrets.transmission-credentials.path;
  };

  age.secrets.transmission-credentials.rekeyFile = ./transmission-credentials.age;

  # The module does not create `download-dir`, and the unit fails to set up its mount namespace
  # without it.
  systemd.tmpfiles.settings.transmission.${cfg.settings.download-dir}.d = {
    inherit (cfg) user group;
    mode = "0775";
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [ cfg.settings.rpc-port ];

  # Binding to the wg0 address fails with EADDRNOTAVAIL until wg0 is up.
  systemd.services.transmission = {
    wants = [ "wireguard-wg0.service" ];
    after = [ "wireguard-wg0.service" ];
  };
}
