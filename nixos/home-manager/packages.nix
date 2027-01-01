{
  config,
  lib,
  pkgs,
  agenix,
  ...
}:
let
  # Link only the usual profile directories of a package. Some packages put
  # other files at the top of their output (lua rocks, node_modules, ...),
  # which home-manager would otherwise link into the root of ~/.nix-profile.
  # Wrappers and scripts in bin/ use absolute store paths, so nothing breaks.
  standardDirsOnly =
    pkg:
    pkgs.runCommand "${pkg.name}-profile" { inherit (pkg) meta; } ''
      mkdir $out
      for d in bin sbin lib libexec include share etc; do
        if [ -e ${pkg}/$d ]; then ln -s ${pkg}/$d $out/$d; fi
      done
    '';

  # Chromium for Playwright. Not `browsers-chromium`: that one lacks
  # chromium-headless-shell, which headless `launch()` uses by default.
  # From the same nixpkgs as the python playwright package, so they match.
  playwrightBrowsers = pkgs.playwright-driver.selectBrowsers {
    withFirefox = false;
    withWebkit = false;
  };

  # Stable path to the browser; the original contains the browser revision.
  playwrightChromium = pkgs.runCommand "playwright-chromium-bin" { } ''
    mkdir -p $out/bin
    ln -s ${playwrightBrowsers}/chromium-*/chrome-linux*/chrome $out/bin/chromium
    test -x $out/bin/chromium
  '';
  gotoolsWithoutModernizeAndPlay = pkgs.symlinkJoin {
    name = "gotools-without-modernize";
    paths = [ pkgs.unstable.gotools ];
    postBuild = ''
      rm -f "$out/bin/modernize"
      rm -f "$out/bin/play"
    '';
  };
in
{
  # optional installs
  options = {
    installBundles = {
      emacs = lib.mkOption { default = true; };
      quarto = lib.mkOption { default = true; };
      pandoc = lib.mkOption { default = true; };
      asciidoc = lib.mkOption { default = true; };
      latex = lib.mkOption { default = true; };
      typst = lib.mkOption { default = true; };
      astro = lib.mkOption { default = true; };
      rust = lib.mkOption { default = true; };
      golang = lib.mkOption { default = true; };
      nim = lib.mkOption { default = true; };
      aws = lib.mkOption { default = true; };
      hetzner = lib.mkOption { default = false; };
      kube = lib.mkOption { default = true; };
      ocaml = lib.mkOption { default = true; };
      elixir = lib.mkOption { default = true; };
      gleam = lib.mkOption { default = true; };
      zig = lib.mkOption { default = true; };
      qmk = lib.mkOption { default = true; };
      ai = lib.mkOption { default = true; };
      jev = lib.mkOption { default = true; };
      webdev = lib.mkOption { default = true; };
      gnome = lib.mkOption { default = false; };
      kde = lib.mkOption { default = false; };
      audio = lib.mkOption { default = true; };
      agenix = lib.mkOption { default = false; };
      vscode = lib.mkOption { default = false; };
      playwright = lib.mkOption { default = true; };
      ledger = lib.mkOption { default = true; };
      # extra PDF tools, including OCR (over 1 GB). The small ones are always installed.
      pdftools = lib.mkOption { default = false; };
      wsl = lib.mkOption { default = false; };
      qemu = lib.mkOption { default = false; };
      # software TPM for qemu VMs (only used when qemu is enabled)
      swtpm = lib.mkOption { default = false; };
      # build qemu with the at24c-eeprom I2C device (only used when qemu is
      # enabled). Not in the binary cache: qemu then compiles locally.
      qemuAt24c = lib.mkOption { default = false; };
      # RAUC update client (bundle creation/inspection)
      rauc = lib.mkOption { default = false; };
    };
  };

  config = {

    # jevgrep ignores environment variables and only reads its own saved
    # credentials. Save the shared TypeSafe key there, again whenever the key
    # file is newer than the credentials (so a rotated key is picked up, but
    # a provider chosen by hand with `jg auth` is otherwise left alone).
    home.activation.jevgrepAuth = lib.mkIf config.installBundles.jev (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        keyFile="$HOME/.config/typesafe/key"
        credFile="''${XDG_CONFIG_HOME:-$HOME/.config}/jevgrep/credentials.json"
        if [ -s "$keyFile" ] && { [ ! -e "$credFile" ] || [ "$keyFile" -nt "$credFile" ]; }; then
          $DRY_RUN_CMD ${pkgs.jevgrep}/bin/jg auth --provider typesafe --stdin \
            < <(${pkgs.coreutils}/bin/tr -d '[:space:]' < "$keyFile") >/dev/null
          echo "jevgrep: saved TypeSafe key from $keyFile"
        fi
      ''
    );

    # Tells Claude Code when and how to use jevr. Links to the checkout, so
    # edits to the skill apply without a rebuild.
    home.file.".claude/skills/jevr" = lib.mkIf config.installBundles.jev {
      source = config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/dotfiles/claude/skills/jevr";
    };

    home.sessionVariables = lib.mkMerge [
      (lib.mkIf config.installBundles.playwright {
        PLAYWRIGHT_BROWSERS_PATH = "${playwrightBrowsers}";
        # the host-dependency check looks in FHS paths and fails on NixOS
        PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
        # the Playwright MCP server (claude-plugins-activate.nix) otherwise
        # looks for Google Chrome in /opt
        PLAYWRIGHT_MCP_EXECUTABLE_PATH = "${playwrightChromium}/bin/chromium";
      })
      (lib.mkIf config.installBundles.ai {
        # openspec sends anonymous usage stats by default
        OPENSPEC_TELEMETRY = "0";
      })
      (lib.mkIf config.installBundles.golang {
        # go defaults to gcc, which is not installed; without it cgo is
        # silently disabled. Use the clang from the base packages instead.
        CC = "clang";
        CGO_ENABLED = "1";
      })
      (lib.mkIf (config.installBundles.elixir || config.installBundles.gleam) {
        # let mix find the nix-provided hex instead of prompting to
        # install it into ~/.mix (which happens when gleam builds mix deps)
        MIX_PATH =
          let hex = pkgs.beam.packages.erlang_28.hex;
          in "${hex}/lib/erlang/lib/hex-${hex.version}/ebin";
      })
    ];

    home.packages =
      with pkgs;
      [
        # basics
        jq
        keychain
        sops
        # disk tools
        ncdu
        dua
        # nixos
        nix-index
        nix-du
        graphviz
        # font
        jetbrains-mono
        # fun tools
        htop
        fortune
        cowsay
        tree
        entr
        # helix
        helix
        # git
        git
        git-filter-repo
        jujutsu
        unstable.worktrunk # `wt` worktree switcher
        # (unstable.callPackage ../packages/zigzag { inherit zellij git openssh; }) # zellij/worktree project manager
        unstable.lazyworktree # worktree TUI
        unstable.lazygit
        # neovim and tools around that
        (standardDirsOnly unstable.neovim) # rplugin.vim
        (standardDirsOnly unstable.tree-sitter) # config.schema.json
        # neovim-nightly-overlay.packages.${pkgs.system}.default
        # neovim-nightly-overlay.packages.${pkgs.system}.tree-sitter
        zellij
        tmux
        yazi
        superfile
        ripgrep
        poppler-utils # pdftotext, pdftoppm, pdfinfo; used by agents to read PDFs
        ast-grep
        fd
        marksman
        mdformat
        markdownlint-cli2
        panache
        taplo
        yaml-language-server
        yamlfmt
        lsp-ai
        vscode-langservers-extracted
        # html lsp
        superhtml
        prettier
        # spelling
        harper
        hunspell
        hunspellDicts.en_US
        hunspellDicts.de_DE
        aspell
        aspellDicts.en
        aspellDicts.de
        # nix
        nil
        nixfmt
        # build
        cmake
        pkg-config
        # shell
        zoxide
        unstable.nushell
        fish
        unstable.carapace
        zsh
        unstable.oh-my-posh
        fzf
        go-task
        just
        inotify-tools
        tailspin
        hexyl
        # programming languages
        gnumake
        patch
        (standardDirsOnly clang) # resource-root
        nodejs
        direnv
        nix-direnv
        # bash programming
        shellspec
        shellcheck
        shfmt
        shellharden
        bash-language-server
        # python
        (python3.withPackages (ppkgs: [
          ppkgs.ansible
          ppkgs.requests
          ppkgs.pip
          ppkgs.python-dateutil
          ppkgs.beautifulsoup4
          ppkgs.openai
          ppkgs.ipython
          ppkgs.pypdf
          ppkgs.pdfplumber
        ]
        ++ lib.optionals config.installBundles.pdftools [
          ppkgs.pymupdf
        ]
        # must come from the same nixpkgs as the browsers below (versions must match)
        ++ lib.optionals config.installBundles.playwright [
          ppkgs.playwright
        ]))
        virtualenv
        unstable.ruff
        unstable.mypy
        basedpyright
        uv
        poetry
        unstable.pyrefly
        unstable.ty
        # pkgs.basedpyright
        # other language servers
        lua-language-server
        stylua
        (standardDirsOnly spectral-language-server) # dist, node_modules
        # lua: one env, so lua actually finds lpeg/busted (rocks dirs hidden)
        (standardDirsOnly (lua.withPackages (ps: [
          ps.luarocks
          ps.lpeg
          ps.busted
        ])))
        # podman
        podman
        podman-tui
        podman-compose
        lazydocker
        # gitlab/github clis
        unstable.glab
        unstable.gh
        # ansible
        ansible
        ansible-lint
        # other usefull tools
        gitleaks
        # put into own condition?
        # fonts
        unstable.nerd-fonts.fira-code
        unstable.nerd-fonts.droid-sans-mono
        # database tools
        harlequin
        # dev tools
        toxiproxy
      ]
      ++ (lib.optionals config.installBundles.emacs [
        emacs
      ])
      ++ (lib.optionals (config.installBundles.quarto) [
        quarto
        svgo
        xmlstarlet
        minisign
        librsvg
      ])
      ++ (lib.optionals (config.installBundles.pandoc || config.installBundles.quarto) [
        pandocBinary
      ])
      ++ (lib.optionals config.installBundles.asciidoc [
        asciidoc-full-with-plugins
      ])
      ++ (lib.optionals config.installBundles.latex [
        # latex
        (texlive.withPackages (
          ps: with ps; [
            scheme-medium
            moderncv
            hyphenat
            paralist
            datetime2
            enumitem
            texpresso
            zathura
            latexrun
            environ
            datetime
            fmtcount
            wallpaper
            numprint
            framed
            fvextra
            upquote
            xurl
            tcolorbox
            newunicodechar
            tikzfill
            opensans
            pdfcol
          ]
        ))
      ])
      ++ (lib.optionals config.installBundles.typst [
        typst
        typstyle
        typst-live
      ])
      ++ (lib.optionals config.installBundles.astro [
        astro-language-server
      ])
      ++ (lib.optionals
        (
          config.installBundles.pandoc
          || config.installBundles.pandoc
          || config.installBundles.quarto
          || config.installBundles.asciidoc
        )
        [
          marksman
          plantuml-headless
          gnuplot
          graphviz
          mermaid-cli
          unstable.manim
          # needed for manim
          pkg-config
          pango
          cairo
          gobject-introspection
        ]
      )
      ++ (lib.optionals config.installBundles.golang [
        # golang
        unstable.go
        unstable.gopls
        unstable.gofumpt
        unstable.goreleaser
        unstable.revive
        unstable.golangci-lint
        unstable.golangci-lint-langserver
        unstable.delve
        gremlins # mutation testing
        gotoolsWithoutModernizeAndPlay
      ])
      ++ (lib.optionals config.installBundles.nim [
        nim
        nimble
      ])
      ++ (lib.optionals config.installBundles.rust [
        cargo
        rustc
        rustfmt
        clippy
        rust-analyzer
      ])
      ++ (lib.optionals config.installBundles.ocaml [
        unstable.opam
        ocaml
      ])
      ++ (lib.optionals config.installBundles.gleam [
        unstable.gleam
      ])
      ++ (lib.optionals (config.installBundles.elixir || config.installBundles.gleam) [
        # elixir/erlang
        beam.packages.erlang_28.elixir
        beam.packages.erlang_28.erlang
        beam.packages.erlang_28.rebar3
        beam.packages.erlang_28.hex
      ])
      ++ (lib.optionals (config.installBundles.zig) [
        zig
        zls
      ])
      ++ (lib.optionals (config.installBundles.webdev) [
        # webdev
        browser-sync
        tailwindcss
      ])
      ++ (lib.optionals config.installBundles.qmk [
        qmk
      ])
      ++ (lib.optionals config.installBundles.kube [
        # helm
        helm-ls
        kubectl
        k9s
      ])
      ++ (lib.optionals config.installBundles.aws [
        unstable.awscli2
        aws-gate
        sops
        s5cmd
        s3cmd
      ])
      ++ (lib.optionals config.installBundles.hetzner [
        hcloud # Hetzner Cloud CLI
        (lib.lowPrio hcloud-upload-image) # upload raw disk images as snapshots; lowPrio: its zsh completion collides with hcloud's _hcloud
        lazyhetzner # TUI for Hetzner Cloud
      ])
      ++ (lib.optionals config.installBundles.ai [
        aider-chat
        claude-code
        codex
        unstable.antigravity-cli # `agy`, replaces gemini-cli
        unstable.opencode
        unstable.openspec # spec-driven development for coding agents
        github-copilot-cli
        lsof
      ])
      ++ (lib.optionals config.installBundles.jev [
        jevr # reads the key file itself (wrapper)
        jevgrep # `jg`; authenticated by home.activation.jevgrepAuth
      ])
      ++ (lib.optionals (config.installBundles.gnome || config.installBundles.kde) [
        kitty
        keepassxc
        brave
        google-chrome
        masterpdfeditor
        evince
        kdePackages.okular
        libsecret
        gobject-introspection
        wofi
        zenity
        cairo
        gimp
        inkscape
        libreoffice
      ])
      ++ (lib.optionals config.installBundles.audio [
        sox
        pulseaudio
        pamix
        openai-whisper
        whisper-cpp
        audacity
        ffmpeg
      ])
      ++ (lib.optionals config.installBundles.gnome [
        gnome-tweaks
        dconf-editor
      ])
      ++ (lib.optionals config.installBundles.agenix [
        agenix.packages.x86_64-linux.default
      ])
      ++ (lib.optionals config.installBundles.vscode [
        vscode
      ])
      ++ (lib.optionals config.installBundles.playwright [
        # The `playwright` CLI comes with the python package. The browsers are
        # deliberately not listed: their store path is referenced by
        # PLAYWRIGHT_BROWSERS_PATH, which keeps them installed without linking
        # chromium-*/ffmpeg-* into the root of ~/.nix-profile.
        imagemagick
        oxipng
      ])
      ++ (lib.optionals config.installBundles.ledger [
        ledger
        hledger
      ])
      ++ (lib.optionals config.installBundles.pdftools [
        # pymupdf is in the python environment above
        mupdf # mutool
        qpdf
        tesseract
        ocrmypdf
      ])
      ++ (lib.optionals config.installBundles.wsl [
        win32yank
      ])
      ++ (lib.optionals config.installBundles.qemu [
        # host-architecture only build: provides qemu-system-x86_64
        (
          if config.installBundles.qemuAt24c then
            # no x86 board selects the at24c-eeprom device, so turn it on
            qemu_kvm.overrideAttrs (old: {
              postPatch = (old.postPatch or "") + ''
                echo "CONFIG_AT24C=y" >> configs/devices/x86_64-softmmu/default.mak
              '';
            })
          else
            qemu_kvm
        )
        # UEFI firmware for VMs: ~/.nix-profile/FV/OVMF_{CODE,VARS}.fd
        OVMF.fd
      ])
      ++ (lib.optionals (config.installBundles.qemu && config.installBundles.swtpm) [
        swtpm
        tpm2-tools
      ])
      ++ (lib.optionals config.installBundles.rauc [
        rauc
      ]);
  };
}
