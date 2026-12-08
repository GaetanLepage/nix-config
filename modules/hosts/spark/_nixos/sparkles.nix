{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.sparkles;
in
{
  imports = [
    inputs.sparkles.nixosModules.default
  ];

  environment.systemPackages = with pkgs; [
    huggingface-cli
  ];

  services.sparkles = {
    enable = true;

    # wg0 address, so the server is only reachable over wireguard.
    # sparkles_server has no API key support.
    host = "10.10.10.9";
    port = 8000;

    # Not downloaded automatically: put the checkpoint in /var/lib/sparkles/models/.
    model = "models/qwen4_recipe_b_plus_h2.q4gb10";
    # Explicit, otherwise the backend silently falls back to a hardcoded `/home/gooning/...` path.
    tokenizerDir = "models/Qwen4-35B-A3B";
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = lib.mkIf cfg.enable [
    cfg.port
  ];

  # Binding to the wg0 address fails with EADDRNOTAVAIL until wg0 is up.
  systemd.services.sparkles = lib.mkIf cfg.enable {
    wants = [ "wireguard-wg0.service" ];
    after = [ "wireguard-wg0.service" ];
  };
}
