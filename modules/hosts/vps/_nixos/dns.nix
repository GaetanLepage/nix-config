let
  hostname = "adguard.glepage.com";
  port = 1080;
in
{
  networking = {
    # Services that are VPN-protected
    hosts = {
      "10.10.10.1" = [
        hostname
        "sparkles.glepage.com"
      ];
      "10.10.10.8" = [
        "deluge.glepage.com"
        "router.glepage.com"
      ];
    };
    # Only expose the DNS resolver to VPN clients.
    # Opening port 53 publicly turns AdGuard Home into an open resolver (DNS amplification).
    firewall.interfaces.wg0 = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 ];
    };
  };

  services = {
    caddy.reverseProxies.${hostname} = {
      inherit port;
      vpn = true;
    };

    adguardhome = {
      enable = true;

      settings = {
        users = [
          {
            name = "admin";
            # bcrypt-encrypted password
            # generated using `nix-shell -p apacheHttpd --command "htpasswd -bnBC 10 '' PASSWORD | tr -d ':'"`
            password = "$2y$10$jFtWc1kUB0Xebs6Pm5nlTOcxABdpdANSEStGp95cJN253PgIBILQ6";
          }
        ];

        http = {
          address = "0.0.0.0:${toString port}";
          session_ttl = "720h";
        };

        dns = {
          bind_hosts = [ "0.0.0.0" ];

          bootstrap_dns = [ "9.9.9.9" ];
        };

        querylog = {
          # Disable saving DNS queries to /var/lib/AdguardHome/data/querylog.json as it quickly
          # gets very heavy.
          file_enabled = false;
        };
      };

      mutableSettings = false;
    };
  };
}
