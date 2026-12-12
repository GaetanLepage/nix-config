{ inputs, ... }:
{
  flake.modules.nixos.agenix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Post-quantum (hybrid ML-KEM-768 + X25519) host identity.
      # SSH host keys cannot be post-quantum, so each host gets a dedicated age identity, generated on
      # activation if missing. The public part is world-readable so that it can be collected (without
      # root) and committed as `age.rekey.hostPubkey`.
      pqIdentityDir = "/var/lib/agenix";
      pqIdentity = "${pqIdentityDir}/host-pq.key";
      pqPubkey = "${pqIdentityDir}/host-pq.pub";
      ageKeygen = lib.getExe' pkgs.age "age-keygen";
    in
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      age = {
        rekey = {
          storageMode = "local";
          masterIdentities = [ ../../../.secrets/identity.age ];
          localStorageDir = ../../../.secrets/nixos/${config.networking.hostName};
        };

        # TRANSITION: secrets are still rekeyed for the SSH host key. Keep it as an identity until every
        # host's `age.rekey.hostPubkey` points to its post-quantum identity.
        # Missing identity files are skipped by agenix.
        identityPaths = [
          pqIdentity
          "/etc/ssh/ssh_host_ed25519_key"
        ];
      };

      system.activationScripts.agenixPqHostIdentity = {
        deps = [ "specialfs" ];
        text = ''
          if [ ! -s ${pqIdentity} ]; then
            echo "[agenix] generating post-quantum host identity ${pqIdentity}"
            install -d -m 0755 ${pqIdentityDir}
            rm -f ${pqIdentity}.tmp
            (umask 077 && ${ageKeygen} -pq -o ${pqIdentity}.tmp 2>/dev/null) \
              && mv -f ${pqIdentity}.tmp ${pqIdentity}
          fi

          if [ -s ${pqIdentity} ]; then
            ${ageKeygen} -y ${pqIdentity} > ${pqPubkey}.tmp \
              && chmod 0644 ${pqPubkey}.tmp \
              && mv -f ${pqPubkey}.tmp ${pqPubkey}
          fi
        '';
      };
    };
}
