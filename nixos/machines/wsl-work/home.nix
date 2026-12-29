{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../overlays.nix
    ../../package-overrides.nix
    ../../home-manager/packages.nix
    ../../home-manager/git-work.nix
    ../../home-manager/gpg.nix
    ../../home-manager/neovim-activate.nix
    ../../home-manager/configs-activate.nix
    ../../home-manager/lazygit-activate.nix
    ../../home-manager/nushell-activate.nix
    ../../home-manager/fish-activate.nix
    ../../home-manager/zellij-activate.nix
    ../../home-manager/uv-tools-activate.nix
    ../../home-manager/direnv-activate.nix
    ../../home-manager/claude-plugins-activate.nix
    ../../home-manager/copilot-activate.nix
    ../../home-manager/zsh.nix
  ];
  home = {
    username = "nathan";
    homeDirectory = "/home/nathan";
    stateVersion = "26.11";
    sessionVariables = {
      # background of "@host" in the prompt (oh-my-posh.yaml)
      PROMPT_HOST_COLOR = "#ec0016";
      noproxy = "*.github.com,*.ghe.com,ghe.com,*.githubusercontent.com,*.githubcopilot.com";
      NOPROXY = "*.github.com,*.ghe.com,ghe.com,*.githubusercontent.com,*.githubcopilot.com";
      NVIM_CONFIG_VARIANT="db";
      # agent started by zellij/scripts/agent-float (Alt a)
      AGENT_FLOAT_DEFAULT = "copilot";
    };
  };

  programs.home-manager.enable = true;
  programs = {
    direnv = {
      enable = true;
      enableZshIntegration = true; # see note on other shells below
      nix-direnv.enable = true;
    };
  };

  fonts.fontconfig.enable = true;

  installBundles = {
    quarto = false;
    pandoc = true;
    asciidoc = true;
    latex = false;
    typst = false;
    rust = true;
    golang = true;
    aws = true;
    kube = false;
    ocaml = false;
    elixir = false;
    gleam = false;
    qmk = false;
    ai = true;
    jev = false;
    wsl = true;
    playwright = false;
    qemu = true;
    swtpm = true;
    qemuAt24c = true;
    rauc = true;
  };

  nixpkgs.config.allowUnfree = true;
}
