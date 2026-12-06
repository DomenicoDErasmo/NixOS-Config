{pkgs, ...}: {
  home.packages = with pkgs; [
    # Nix Formatter
    alejandra

    # Bash LSP
    bash-language-server

    # Better cat
    bat

    # Rust installer for certain dependencies
    cargo

    # Terminal Bonsai ASCII Art
    cbonsai 

    # Claude Code
    claude-code

    # Matrix animations
    cmatrix

    # CLI for codecrafters projects
    codecrafters-cli

    # Repeats text
    cowsay

    # Better LS
    eza
    
    # View system details
    fastfetch

    # Better find
    fd

    # Random text
    fortune

    # Fuzzy find
    fzf

    # Make dependencies
    gnumake

    # Performance measuring
    hyperfine

    # Image to ASCII art
    jp2a

    # JSON parsing
    jq

    # Random gradient to cat
    lolcat

    # Markdown Linting
    markdownlint-cli2

    # Markdown LSP
    marksman

    # Nix LSP
    nixd

    # Code formatter (like Markdown)
    prettier

    # Better grep
    ripgrep

    # CSS LSP
    vscode-css-languageserver

    # Wikipedia TUI
    wiki-tui
  ];

  news.display = "silent";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
