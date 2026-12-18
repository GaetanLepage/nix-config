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
    settings = {
      served-model-name = "mistralai/NemoChonk-Nano-95B-A7B-Preview";

      # vLLM otherwise defaults to the model's full 1M context, whose KV cache does not fit next
      # to the ~63 GB of weights in GB10's ~120 GB usable memory.
      max-model-len = 131072;

      # GB10's memory is shared with the CPU, which vLLM cannot see: the default of 1.0 grows the
      # KV cache into all of it (~116 GiB). 0.7 leaves ~36 GiB for the system and nix builds and
      # still fits ~25 GiB of KV cache.
      gpu-memory-utilization = 0.7;
    };

    # wg0 address: only reachable over wireguard, and publicly through `llm.glepage.com` on the
    # vps (`modules/hosts/vps/_nixos/llm-api.nix`).
    host = "10.10.10.9";
    port = 8001;

    # vLLM then requires `Authorization: Bearer <key>` on `/v1/*`, with any of the keys in
    # `nemochonk-api-keys.age`, a YAML file read through `--config`:
    #
    #   api-key:
    #     - <key>  # gaetan: opencode, open-webui
    #     - <key>  # alice
    #
    # `VLLM_API_KEY` only takes one key, and `--api-key` on the command line would put the keys
    # in the nix store. An empty list disables authentication altogether.
    extraArgs = [
      "--config"
      "/run/credentials/nemochonk.service/api-keys.yaml"
    ];
  };

  age.secrets.nemochonk-api-keys.rekeyFile = ./nemochonk-api-keys.age;

  networking.firewall.interfaces.wg0.allowedTCPPorts = lib.mkIf cfg.enable [
    cfg.port
  ];

  # Binding to the wg0 address fails with EADDRNOTAVAIL until wg0 is up.
  systemd.services.nemochonk = lib.mkIf cfg.enable {
    wants = [ "wireguard-wg0.service" ];
    after = [ "wireguard-wg0.service" ];

    # The unit runs with `DynamicUser`, so it cannot read the root-owned agenix secret directly.
    # vLLM requires the `.yaml` extension.
    serviceConfig.LoadCredential = [
      "api-keys.yaml:${config.age.secrets.nemochonk-api-keys.path}"
    ];
  };
}
