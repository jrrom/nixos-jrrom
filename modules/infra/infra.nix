# infra — cloud resources, written in Nix (terranix) and applied with OpenTofu.
# Entry point: declares the `infra` module and the `os-infra` command.
# Every .nix file here adds resources to `infra`. OpenTofu also runs in this
# folder: terraform.tfstate (encrypted) and .terraform.lock.hcl are committed.
{
  inputs,
  config,
  lib,
  ...
}:
{
  options.infra = lib.mkOption {
    type = lib.types.deferredModule;
    default = { };
    description = "Terranix module: every file in modules/infra adds to it.";
  };

  config = {
    infra = {
      terraform.required_providers.oci = {
        source = "oracle/oci";
        version = "~> 8.0"; # exact version pinned in .terraform.lock.hcl
      };
      provider.oci.config_file_profile = "DEFAULT"; # API key in ~/.oci (not in git)

      variable.compartment_ocid = {
        type = "string";
        sensitive = true; # from secrets/infra.yaml, via os-infra
      };
    };

    perSystem =
      { pkgs, ... }:
      let
        tfConfig = inputs.terranix.lib.terranixConfiguration {
          inherit pkgs;
          modules = [ config.infra ];
        };
      in
      {
        # os-infra <any tofu command>: os-infra plan, os-infra apply, os-infra output
        packages.os-infra = pkgs.writeShellApplication {
          name = "os-infra";
          runtimeInputs = [
            pkgs.opentofu
            pkgs.sops
            pkgs.jq
            pkgs.git
          ];
          text = ''
            : "''${SOPS_AGE_KEY_CMD:?run inside nix develop}"
            cd "$(git rev-parse --show-toplevel)/modules/infra"
            ln -sf ${tfConfig} config.tf.json

            # One decrypt (one KeePassXC prompt) for both secrets
            secrets=$(sops -d --output-type json ../../secrets/infra.yaml)
            TF_VAR_compartment_ocid=$(jq -r '.["oci-compartment"]' <<<"$secrets")
            passphrase=$(jq -r '.["tofu-passphrase"]' <<<"$secrets")
            export TF_VAR_compartment_ocid

            # State encryption; kept out of config.tf.json so the passphrase never hits the Nix store
            TF_ENCRYPTION=$(cat <<HCL
            key_provider "pbkdf2" "main" {
              passphrase = "$passphrase"
            }
            method "aes_gcm" "main" {
              keys = key_provider.pbkdf2.main
            }
            state {
              method = method.aes_gcm.main
              enforced = true # never read or write unencrypted state
            }
            HCL
            )
            export TF_ENCRYPTION

            [ -d .terraform ] || tofu init -input=false
            tofu "$@"
          '';
        };
      };
  };
}
