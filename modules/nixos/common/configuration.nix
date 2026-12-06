# NixOS settings shared by every host (computers and WSL).
{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.home-manager.nixosModules.default
  ];

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  # Host-specific packages are added in each host's configuration.nix.
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    zsh
    home-manager
  ];

  # Make Neovim the system-wide editor (e.g. for Claude Code's Ctrl-G, git,
  # sudoedit). Home Manager also sets these in common/neovim/neovim.nix, but
  # its session vars are only sourced once per session, so a shell that
  # inherits that "already sourced" flag keeps NixOS's default EDITOR=nano.
  # Setting them here overrides the nano default at the system level.
  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  programs.zsh.enable = true;

  # direnv for automatic dev shell loading
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  users.users.domenico = {
    isNormalUser = true;
    initialPassword = "domo";
    description = "Domenico D'Erasmo";
    extraGroups = ["networkmanager" "wheel"];
    shell = pkgs.zsh;
  };

  security.sudo.wheelNeedsPassword = false;

  nix.settings.trusted-users = ["root" "domenico"];

  # Allow flakes
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Prebuilt neovim-nightly-overlay binaries
  nix.settings.extra-substituters = ["https://nix-community.cachix.org"];
  nix.settings.extra-trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];

  # For dynamic linkers, such as running VS Code
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      curl
      libgcc
    ];
  };
}
