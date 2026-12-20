{ config, lib, ... }:
{
  # The raw `VLLM_API_KEY` of nemochonk on spark (same value as its
  # `modules/hosts/spark/_nixos/nemochonk-env.age`).
  age.secrets.nemochonk-api-key.rekeyFile = ./nemochonk-api-key.age;

  # opencode reads it with `{env:...}`: `{file:...}` would not expand the `$XDG_RUNTIME_DIR` in
  # the secret's path.
  home.sessionVariables.NEMOCHONK_API_KEY = "$(cat ${config.age.secrets.nemochonk-api-key.path} 2>/dev/null || true)";

  programs.opencode = {
    enable = true;

    settings = {
      model = lib.mkDefault "mistral/mistral-5-flash";

      # nemochonk (vLLM) on spark, through its public endpoint on the vps so that it also works
      # off wireguard. See `modules/hosts/spark/_nixos/nemochonk.nix` and
      # `modules/hosts/vps/_nixos/llm-api.nix`.
      provider.spark = {
        npm = "@ai-sdk/openai-compatible";
        name = "spark (NemoChonk)";

        options = {
          baseURL = "https://llm.glepage.com/v1";
          apiKey = "{env:NEMOCHONK_API_KEY}";
        };

        # Keys have to match the `id` served by /v1/models, which vLLM takes from its
        # `--served-model-name`.
        models."mistralai/NemoChonk-Nano-95B-A7B-Preview" = {
          name = "NemoChonk Nano";
          # Served with vLLM's mistral reasoning and tool-call parsers.
          reasoning = true;
          tool_call = true;
          attachment = true;
          modalities = {
            input = [
              "text"
              "image"
            ];
            output = [ "text" ];
          };
          limit = {
            # vLLM's `--max-model-len`, shared by the prompt and the output.
            context = 131072;
            output = 32768;
          };
        };
      };

      permission = {
        external_directory = {
          # /nix/store entries are world-readable (RO) anyway
          "/nix/store" = "allow";
        };
      };
    };
  };

  home.shellAliases.oc = "opencode";
}
