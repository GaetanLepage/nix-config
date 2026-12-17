let
  domain_name = "glepage.com";
in
{
  services.caddy = {
    virtualHosts = {
      ${domain_name}.extraConfig = ''
        handle_path /df {
            redir https://github.com/GaetanLepage/nix-config
        }

        root * /var/www/personal_website/
        encode gzip

        file_server browse
      '';
    };

    reverseProxies = {
      "jellyfin.${domain_name}" = {
        localIp = "10.10.10.8";
        port = 8096;
      };
      # Transmission web UI on spark, password-protected.
      "transmission.${domain_name}" = {
        localIp = "10.10.10.9";
        port = 9091;
      };
      "bbox.${domain_name}" = {
        localIp = "feroe.${domain_name}";
        tlsInsecureSkipVerify = true;
        port = 6969;
        vpn = true;
      };
    };
  };
}
