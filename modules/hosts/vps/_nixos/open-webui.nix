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

        # Unauthenticated (nemochonk has no `VLLM_API_KEY` yet), but open-webui insists on a
        # non-empty value.
        OPENAI_API_KEY = "unused";
      };
    };
  };
}
