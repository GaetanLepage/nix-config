{
  # Public OpenAI-compatible endpoint for nemochonk (vLLM) on spark, reached over wireguard.
  # Authentication is done by vLLM itself (`VLLM_API_KEY`), see
  # `modules/hosts/spark/_nixos/nemochonk.nix`.
  #
  # Only `/v1/*` is forwarded: vLLM only checks the key on `/v1` (and a few other prefixes), and
  # also serves routes such as `/metrics`, `/health` and `/tokenize` without one.
  services.caddy.virtualHosts."llm.glepage.com".extraConfig = ''
    handle /v1/* {
        reverse_proxy 10.10.10.9:8001
    }

    handle {
        respond 404
    }
  '';

  # OpenAI-compatible endpoint for sparkles_server on spark, see
  # `modules/hosts/spark/_nixos/sparkles.nix`.
  # VPN-only: sparkles_server has no authentication.
  services.caddy.reverseProxies."sparkles.glepage.com" = {
    localIp = "10.10.10.9";
    port = 8000;
    vpn = true;
  };
}
