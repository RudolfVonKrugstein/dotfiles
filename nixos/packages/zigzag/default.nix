{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  zellij,
  worktrunk,
  git,
  gh,
  openssh,
  mosh,
}:

# Follows upstream's package.nix. To update: bump `version`, replace both
# hashes with lib.fakeHash, rebuild and copy in the reported hashes.
let
  runtimeDependencies = [
    zellij
    worktrunk
    git
    gh
    openssh
    mosh
  ];
in
rustPlatform.buildRustPackage (final: {
  pname = "zigzag";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "arkan";
    repo = "zigzag";
    rev = "v${final.version}";
    hash = "sha256-k4ALB25tuSyLU8LJNmYuql6PdwR0GFFqpO7ZNosJhYM=";
  };
  sourceRoot = "${final.src.name}/zigzag";

  cargoHash = "sha256-5TqJXEXx9NnRD3uSUdUYUCC7nHPy0Ps7FVHi90dNbyU=";

  cargoBuildFlags = [
    "--package"
    "zigzag-cli"
    "--bin"
    "zigzag"
  ];
  # tests need zellij/git state; upstream runs them in CI
  doCheck = false;

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram "$out/bin/zigzag" \
      --prefix PATH : ${lib.makeBinPath runtimeDependencies}
  '';

  meta = {
    description = "TUI/CLI project manager for Zellij sessions and git worktrees";
    homepage = "https://github.com/arkan/zigzag";
    mainProgram = "zigzag";
    platforms = lib.platforms.unix;
  };
})
