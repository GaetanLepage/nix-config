let
  interface = "enp1s0";

  # Hetzner Cloud assigns a /64 (2a01:4f8:1c1c:eb4::/64) but does not hand it out via SLAAC or
  # DHCPv6: it has to be configured statically. The gateway is always `fe80::1`.
  # Keep in sync with `vpsIpv6` in `modules/flake/dns/default.nix`.
  ipv6Address = "2a01:4f8:1c1c:eb4::64";
in
{
  networking.networkmanager.ensureProfiles.profiles.wan = {
    connection = {
      id = "wan";
      type = "ethernet";
      interface-name = interface;
      # Take precedence over NetworkManager's auto-generated default profile.
      autoconnect-priority = 100;
    };

    ipv4.method = "auto";

    ipv6 = {
      method = "manual";
      address1 = "${ipv6Address}/64";
      gateway = "fe80::1";
    };
  };
}
