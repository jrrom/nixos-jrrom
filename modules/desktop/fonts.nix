{ config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.desktop = { pkgs, ... }: {
    console.font = c.font.console;

    fonts.fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <match target="pattern">
            <edit name="dpi" mode="assign">
              <double>${c.font.dpi}</double>
            </edit>
          </match>
        </fontconfig>
      '';
    };
  };
}
