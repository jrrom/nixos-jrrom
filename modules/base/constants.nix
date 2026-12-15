{ lib, ... }:
{
  options.constants = lib.mkOption {
    type = lib.types.attrs;
    default = rec {
      # --- You ---
      admin = "jrrom"; # owns the repo
      sshKeys = [
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAO5iNTV+pIWCYS1RebJuToURGLbzvBwTS6RDjojipce3vW4uZzLTfoG94qMTMieYgnNAFu1qDKDVXqINbsPtb38eY8foNmvlVXh7aQRwjVrmeWtdO9rQFcl2NCOlCTX6isNH2LZP0KWSJVx0qPRedi/uf1YeyCHhvcsZP2jjL/g+tYsZguxwV4hzPcukAE499DxOMtjqhH2xKCxHCsxVhOV/eYd9GHtovYHJma/clt+Grje4a6CpBVWXWbQENOkdWCYAIDP5GLHKjMu1fe+YVlk8ldFvewNuHWAdyhibMUZ+Cj8Qo85D/c7hpfde2KPtXOxFrv2fjG47nCdbJ4XFCT7by5b/edhJ2yys/JNEH5CP1EeFSrtOisejZEyHzFFNwIhvfGtqrzykMHqa2CVf3IVBrtTjW5nTsLNr8LYZZnjjmUd84rHqCfIPpU8jZfzYFOIFELJ86mayCs2Ucey5jIFPqMhpYFzIPEDZ6AaYjrOxD1r7/M3y3YbN/OJ1Wg9L1vAevs6hZ6UhipJHn/RHl+CrJbJfnH7vPadXgC/DVbnG7bOBQCuW153udWAlRVNLzjrXuED4P5e/cAWefcoxHen6E4C30Gp/NrXD2crNqcH4ZssQPOzSdBuFyhpEHvTBNZCp5MZKtwsNKtarrFTppmzAUP00oBGw6B92N/cerxjRMFidyaevBv8i9Bj7L44BRivxHf/sg1W/+x54q8/H7xVRVuBrzOxEC+1d/XALj7t++PYYpOLsu0EFAOyBZ672pzGJGGozAZRDfsvqMWVLe+alVlsWaJL2FZsjemXimrUXLD84HiN/7luJpIyFVTQsQ9QJYnAzQ4LLh0LSbs2e6zqjWpVrLYMR5N81mL34gs6k4VytMChCkx2KcGiwM/LMyfGP85oHJ+Q8b4gnjDbOOpD9iLMOunrfO+6LAJh7buBNwZyfwiCAgrSSuMwpKUVjnL7oDrMRrphAvdMBHZgmgqJdsQMSIEmXljcCoxhgjVoPhlHz8zvp9UYrB0I5UgfXpfLKrfCY6y4TrqMUeygGSyEDla0Eryn490r/pl8xCnj/XQ0rNvsiVrJ1KG7XjyUPdAra/9XdDuLkTrRwRvTK8LznziMEHykIMurrYIiewyadP74QcVrlpDbrmaYNAAuTEX0WqIFJFRcL+TH81APx4HHnTCGgB2w0OVmUnl7dfUynpAy20WZ58ugOZdCfRtsIqa+T2EiohYdasjwAPHbvUrxjYseTQuW6LBWQZkeiLGzEEgcxlcTNkNPRcZrVliqjUYchl0qksFkcB1o9nFe3MYJGfNZhhJkoFD0OZyLkK3HzSVZMwzoOSaXWcKeP2SfwHCjRT3UYFqUlaUT01mt3988ORCY4n7ZFXu5x47k8wTpT64u6dF1bMH34ALyjM85Cxtp3Y2wLr3oWDsxMJoinQQ0VpE0ddXkWu62gnEIUvOkfGNjY1eywtUef+E/BpJnf9oktsa9p5Z3rTk6XtAUNuQEtnIJokIdggJjQ5uJToHepB0kRzxn5ZSRMOhrQbdOblcEKibKpnKVAekXBMvRF5vyGsCotVMINCfGCC/Xb3fy1nrJ/XDjbSuW4GJ+OaH7sU1S2v9wREaDnwtuaxAGui3szNwscjcZqC42q4hbC3B4y60W+aZnDnxE8x+osX990ZKR/NZ353WzhmLvhci7JrmzzeVQAMQkA4N+aTesDf+hvwiB5TJllp5WG5GubTZNzNIIOoI7ifoXttnbVnXKBoOeCQbQGCiKIdWVgvJmq4/3voHOLp+pmxWdGCQETn+FvW maintainer@jrrom.com"
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAjsw3eOKdClVGR9svHtnagy/wm0A6WTcXaYlK+xBQrrVoP9VWFIUNCa0LkvT2y1bOOeZeCAjSGBLjfAfT5GnXZneVotvysTK12c4WK0JJ0WSAfMIj0CKVaB4vOOMsQ8bpRNtnOvyOz9J+acaVLJEdpYbqumXwADjB5c/WCcwk5kIpdEvVVEurhGd7TBy4gfHq9c9WSzcxWm+r3GDVsD6MONdGuExrvKsikb7HiRu4hDKcSDCeo+T4LtmapKaI8ZIfZPLo4hEfIIM27k0jy3g00csZcUeo8BfmDJUftf7Q+1aoKHxa3FJC/9+4SLBavUzPEMASAg53EMuK24daCH49izLszL6+m/NBbki9hwYof6NNRi7fiOyMXVgdsXeaTeT6SLJfxjNVLx8W9eZUd8S/l13xlmOgWUQrpYxrOSZ3qK316F9FjamyA11kficLlMHcLMAY/5RccYYG5j5hykX13qsr9GXZtYtal4i4pdk7d7qeSmT4eTMgDiV81DSpUXN+Gy42jQLLy4/2/qjwfV0QMtg7+wWkWpSTyaj3YnwS2t4TQbX+AK1w1DsBCRUSpuNU0CBS7MAWq+UNo7ifzHhHMJ8aMVdyr1qtgp+grZprhH4Llvx1vSQ9dA4F17lOPeY0dqJST6s75ll6/AVk6N0RzyQR7lk4qe52isWbTQa7ssrx8mEVZgfTTEH3GghnPK/9O1E5/yAsbqJrKwpQmMiyw6mUx+/vO+UtbqYaF5MmthVeI8vkGjILXqwduPXNtuPJzm4C7PW9IlL6j2iIabyDd7HAG5sDREHXy2Tb/2knvt/7HQdyBC0oibI3tjv9tGiNzjGrLrNFraba9C4bW49HoFpqfEnxe8do2C4i5rOAydZP0NuhnS82QeoI/OpuKQFwY8mm2gje2751uotMmFITF/LK8r2pXeCFc8KkY5FA8oXnaS1SNdSUCZ40kthXCoWtr8m411mYTVq0HOqRUmYFFZUwrlTwVVlN5c9w1yZAHUrgVrBtbGdig0T98PhFgoPWeoVT+sgMxz9GyvR6e5VpyPy4su1QW8tFD8gcaoQjza4uubo6lNqNXQgn6rhuCAoZ9ln1/oIlrPGRLl5d37lsEU6ECIS+dKyHzF8OmbNnRiAFBW8PJluMzUUU01GqonJqQSRZSXjp//4998CiqYqHObAUUGRdpUT86a2/h8l1uc8WCYpUENMQzuBGkIzqPdGv2GmKyCKpT9u/rRIa+EohoTdn3mkp0xD2tBwkniIg38mETfnTDXJBpDl0hiBPfGf/7jwZKLdnvcnqhIUHEEWpxKLUHs9wGr95BK8VCq9H+yTkx2WEm/i00wjyfrUcIh9ScN0nMrBaeOOgoIqtk5vZnPGs7vMqKDbFQqXSef0W2poBGrzG5dWcTTiJXYvFKGhfWF4qoxyj5Ldlz/aYvEtoholXXP31qrt32QD4haz0gQysBwZZPS6Xu54zFgIdCqiXrx94xDdDipCX3smopqg3xtAnSxYxs7Xs2ZSUzpUd6keVkVcu0kvDCGt0FQpgxJm+452HKAJqbCwSXMDzmoo5A2AEJPhzMM2iiJXcTrZWaNxZVRPUTSGhS4ZZB6+8UGlzhiDHF63Yl3gJORCQDKCLJ8nO40Vxa8vqnTHAQCejrhDUq6UElfeZR+NimtdKmuOqLBBISIDX9PQYvSawoX7m7Df7oS1d0djIrw0BGHqHzDgxg967FPT0wZCpM6QqbTNPFVrQuurO8+nqxruFSnS9/jzjudC9CxiOlTKJxoKogSW5PxSUMqpSdLAaMIXKlIUa phone"
      ];

      # --- Repo & secrets  ---
      repo = "/home/${admin}/nixos-jrrom";
      sops = {
        keepassDb = "/home/${admin}/kDrive/Passwords.kdbx";
        keepassEntry = "Centre/sops-nix";
      };

      # --- Look & feel (for every user) ---
      theme = {
        gap = 16;
        mode = "dark";
        builtinSource = "Gruvbox";
      };

      cursor = {
        size = 24;
        name = "Bibata-Modern-Ice";
        pkg = "bibata-cursors"; # nixpkgs name
      };

      font = {
        mono = "Maple Mono";
        sans = "Alegreya Sans";
        console = "Lat2-Terminus16"; # in kbd
        symbols = "Symbols Nerd Font Mono";
        dpi = "142";
      };

      # --- Emacs (read by desktop/emacs/config.org) ---
      emacs.denoteDir = "~/kDrive/Denote"; # ~ = whoever runs emacs

      # --- Selfhosted ---
      selfhosted = rec {
        host = "oracle"; # hostName of the machine running the services

        # Each of the below gets an entry
        websites = {
          jrrom = "https://jrrom.com";
        };

        ports = {
          gatus = 8080;
          linkding = 9090;
          ntfy = 2586;
          pdf = 8123;
          tools = 8124;
          cyberchef = 8125;
        };

        urls = lib.mapAttrs (_: port: "http://${host}:${toString port}") ports;
      };
    };
  };
}
