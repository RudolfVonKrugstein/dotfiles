{
  config,
  lib,
  pkgs,
  ...
}:
# Installs Claude Code plugins, on machines with the `ai` bundle. Each plugin
# also needs the bundle of its language or tool.
#
# Only installs when a plugin is missing: a plugin disabled by hand stays
# disabled, and updates are left to `claude plugin update <plugin>`.
let
  bundles = config.installBundles;

  plugins =
    (lib.optionals bundles.gleam [
      {
        id = "gleam@gleam";
        marketplace = "RudolfVonKrugstein/claude-gleam";
      }
    ])
    ++ (lib.optionals bundles.golang [
      {
        id = "gopls-lsp@claude-plugins-official"; # gopls is in the golang bundle
        marketplace = "anthropics/claude-plugins-official";
      }
    ])
    ++ (lib.optionals bundles.playwright [
      {
        # browser: PLAYWRIGHT_MCP_EXECUTABLE_PATH in packages.nix
        id = "playwright@claude-plugins-official";
        marketplace = "anthropics/claude-plugins-official";
      }
    ]);

  installPlugin =
    { id, marketplace }:
    ''
      if ! ${pkgs.jq}/bin/jq -e '.enabledPlugins | has("${id}")' "$HOME/.claude/settings.json" >/dev/null 2>&1; then
        # Needs git and network; a failure must not abort the switch.
        if (
          export PATH="${lib.makeBinPath [ pkgs.git pkgs.openssh ]}:$PATH"
          $DRY_RUN_CMD "$claude" plugin marketplace add ${marketplace} >/dev/null &&
            $DRY_RUN_CMD "$claude" plugin install ${id} >/dev/null
        ); then
          echo "Claude plugin ${id}: installed"
        else
          echo "Claude plugin ${id}: install FAILED, will be retried on the next switch" >&2
        fi
      fi
    '';
in
{
  config = lib.mkIf (bundles.ai && plugins != [ ]) {
    home.activation.claudePlugins = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      claude="${pkgs.claude-code}/bin/claude"
      ${lib.concatMapStrings installPlugin plugins}
    '';
  };
}
