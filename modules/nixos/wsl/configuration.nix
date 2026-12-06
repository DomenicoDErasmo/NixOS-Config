# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL
#
# Settings shared with the computers live in ../common/configuration.nix.
{inputs, ...}: {
  imports = [
    ../common/configuration.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  wsl = {
    enable = true;
    defaultUser = "domenico";
  };

  # direnv for automatic dev shell loading
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  users.users.domenico.uid = 1000;

  home-manager = {
    extraSpecialArgs = {inherit inputs;};
    useGlobalPkgs = true;
    users = {
      "domenico" = import ../../home-manager/wsl/home.nix;
    };
  };

  system.stateVersion = "25.05"; # Did you read the comment?
}
