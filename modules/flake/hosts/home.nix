{
  inputs,
  lib,
  config,
  self,
  ...
}:
let
  inherit (lib) types mkOption;
  inherit (import ./_utils { inherit lib inputs; }) baseHostModule;
in
{
  options = {
    homeHosts =
      let
        hostType = types.submodule [
          baseHostModule
          (
            { name, ... }:
            {
              finalPackage = self.homeConfigurations.${name}.activationPackage;

              specialArgs = {
                configName = name;
                nhSwitchCommand = "nh home switch --configuration ${name}";
              };

              modules = [
                config.flake.modules.homeManager.core
                (
                  {
                    pkgs,
                    config,
                    lib,
                    ...
                  }:
                  let
                    pqIdentity = "${config.xdg.configHome}/agenix/identity-pq.key";
                    ageKeygen = lib.getExe' pkgs.age "age-keygen";
                  in
                  {
                    home.homeDirectory =
                      let
                        inherit (pkgs.stdenv) hostPlatform;
                        prefix =
                          if hostPlatform.isLinux then
                            "home"
                          else if hostPlatform.isDarwin then
                            "Users"
                          else
                            throw "Invalid hostPlatform: ${hostPlatform}";
                      in
                      "/${prefix}/${config.home.username}";

                    nix.package = pkgs.nix;

                    # TRANSITION: keep the SSH identity until `age.rekey.hostPubkey` points to the
                    # post-quantum identity below.
                    # Missing identity files are skipped by agenix.
                    age.identityPaths = [
                      pqIdentity
                      "${config.home.homeDirectory}/.ssh/agenix"
                    ];

                    # Post-quantum (hybrid ML-KEM-768 + X25519) age identity, generated if missing.
                    # Its public part is written next to it, to be committed as `age.rekey.hostPubkey`.
                    home.activation.agenixPqIdentity = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
                      if [ -z "''${DRY_RUN:-}" ]; then
                        if [ ! -s ${pqIdentity} ]; then
                          echo "[agenix] generating post-quantum identity ${pqIdentity}"
                          mkdir -p "$(dirname ${pqIdentity})"
                          rm -f ${pqIdentity}.tmp
                          (umask 077 && ${ageKeygen} -pq -o ${pqIdentity}.tmp 2>/dev/null) \
                            && mv -f ${pqIdentity}.tmp ${pqIdentity}
                        fi
                        if [ -s ${pqIdentity} ]; then
                          ${ageKeygen} -y ${pqIdentity} > ${pqIdentity}.pub
                        fi
                      fi
                    '';
                  }
                )
              ];
            }
          )
        ];
      in
      mkOption {
        type = types.attrsOf hostType;
        default = { };
      };
  };

  config = {
    flake.homeConfigurations =
      let
        mkHost =
          configName: options:
          inputs.home-manager.lib.homeManagerConfiguration {
            extraSpecialArgs = options.specialArgs;
            inherit (options) pkgs modules;
          };
      in
      lib.mapAttrs mkHost config.homeHosts;
  };
}
