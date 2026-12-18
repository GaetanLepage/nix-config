let
  domain = "chat.glepage.com";
  port = 1880;
in
{
  services = {
    caddy.reverseProxies.${domain} = {
      inherit port;
      vpn = false;
    };

    open-webui = {
      enable = true;

      inherit port;

      environment = {
        # Setting `environment` replaces the module default wholesale, so the telemetry opt-outs
        # have to be repeated here.
        SCARF_NO_ANALYTICS = "True";
        DO_NOT_TRACK = "True";
        ANONYMIZED_TELEMETRY = "False";

        WEBUI_URL = "https://${domain}";

        # vLLM exposes an OpenAI-compatible API, so it is configured as a plain OpenAI provider
        # and advertises its `--served-model-name` as the model name.
        ENABLE_OLLAMA_API = "False";

        # nemochonk on spark's wireguard address, see `modules/hosts/spark/_nixos/nemochonk.nix`.
        OPENAI_API_BASE_URL = "http://10.10.10.9:8001/v1";

        # Placeholder: nemochonk requires its `VLLM_API_KEY`, which is set in open-webui's admin
        # settings (Connections) instead. Like the URL above, this is only read on first start;
        # afterwards the value stored in open-webui's database wins.
        OPENAI_API_KEY = "unused";
      };
    };
  };
}
