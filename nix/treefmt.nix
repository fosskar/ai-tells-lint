{
  lib,
  pkgs,
  ...
}:
let
  statix-fix = pkgs.writeShellScriptBin "statix-fix" ''
    for file in "$@"; do
      ${lib.getExe pkgs.statix} fix "$file"
    done
  '';
in
{
  imports = [ ./treefmt-module.nix ];

  runtimeInputs = [
    pkgs.deadnix
    pkgs.nixfmt-rs
    pkgs.prettier
    pkgs.ruff
    pkgs.taplo
    statix-fix
  ];

  # test inputs: tells on purpose, and reformatting would move the expected
  # columns
  settings.global.excludes = [ "fixtures/*" ];

  programs.ai-tells-lint = {
    enable = true;
    # contains tells on purpose
    excludes = [ "rules.toml" ];
  };

  settings.formatter = {
    nixfmt = {
      command = "nixfmt";
      includes = [ "*.nix" ];
    };
    deadnix = {
      command = "deadnix";
      options = [ "--edit" ];
      includes = [ "*.nix" ];
    };
    statix = {
      command = "statix-fix";
      includes = [ "*.nix" ];
    };
    ruff-check = {
      command = "ruff";
      options = [
        "check"
        "--fix"
        "--no-cache"
        "--extend-select"
        "I"
      ];
      includes = [
        "*.py"
        "*.pyi"
      ];
    };
    ruff-format = {
      command = "ruff";
      options = [
        "format"
        "--no-cache"
      ];
      includes = [
        "*.py"
        "*.pyi"
      ];
    };
    taplo = {
      command = "taplo";
      options = [ "format" ];
      includes = [ "*.toml" ];
    };
    prettier = {
      command = "prettier";
      options = [ "--write" ];
      includes = [
        "*.cjs"
        "*.css"
        "*.html"
        "*.js"
        "*.json"
        "*.json5"
        "*.jsx"
        "*.md"
        "*.mdx"
        "*.mjs"
        "*.scss"
        "*.ts"
        "*.tsx"
        "*.vue"
        "*.yaml"
        "*.yml"
      ];
    };
  };
}
