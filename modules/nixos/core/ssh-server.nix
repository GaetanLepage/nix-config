{
  flake.modules.nixos.ssh-server =
    { primaryUser, ... }:
    {
      services.openssh = {
        enable = true;

        settings = {
          PasswordAuthentication = false;
          # Keyboard-interactive goes through PAM and would still accept the user's password.
          KbdInteractiveAuthentication = false;
        };
      };

      users.users =
        let
          persoKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEJSonNBBb1DlhaO4EfMh3TbIIsV25phZQ9vp/qKOw9E";
        in
        {
          ${primaryUser}.openssh.authorizedKeys.keys = [ persoKey ];
          root.openssh.authorizedKeys.keys = [ persoKey ];
        };
    };
}
