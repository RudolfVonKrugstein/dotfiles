{
  config,
  lib,
  pkgs,
  ...
}:
# Language servers for GitHub Copilot CLI, on machines with the `ai` bundle.
# Only imported at work, Copilot is not used elsewhere.
let
  bundles = config.installBundles;
in
{
  config = lib.mkIf (bundles.ai && bundles.golang) {
    # gopls is in the golang bundle
    home.file.".copilot/lsp-config.json".source =
      (pkgs.formats.json { }).generate "copilot-lsp-config.json" {
        lspServers.go = {
          command = "gopls";
          args = [ "serve" ];
          fileExtensions.".go" = "go";
        };
      };
  };
}
