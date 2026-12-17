{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.services.nemochonk;
in
{
  imports = [
    inputs.nemochonk.nixosModules.default
  ];

  services.nemochonk = {
    enable = true;

    # Mistral 5 NemoChonk Nano (95B-A7B, MXFP4, ~63 GB), downloaded by transmission.
    # Flash (~258 GB) does not fit in GB10's 128 GB.
    model = "/srv/torrents/NemoChonk.2026.Nano.95BA7B.MXFP4-MiSTRAL";
    # The Hugging Face repo id, which is what clients see when vLLM serves the model from HF.
    settings.served-model-name = "mistralai/NemoChonk-Nano-95B-A7B-Preview";

    # wg0 address, so the server is only reachable over wireguard.
    # No API key yet: set `environmentFile` with `VLLM_API_KEY=...` to require one.
    host = "10.10.10.9";
    port = 8001;
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = lib.mkIf cfg.enable [
    cfg.port
  ];

  # Binding to the wg0 address fails with EADDRNOTAVAIL until wg0 is up.
  systemd.services.nemochonk = lib.mkIf cfg.enable {
    wants = [ "wireguard-wg0.service" ];
    after = [ "wireguard-wg0.service" ];
  };
}
