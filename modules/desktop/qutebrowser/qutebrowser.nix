{ inputs, config, ... }:
let
  c = config.constants;
in
{
  flake.homeModules.desktop = { config, pkgs, ... }: {

  };
}
