{
  lib,
  rustPlatform,
  fetchFromGitHub,
  buildPackages,
}:

# Zellij plugin (wasm). Call with pkgs.pkgsCross.wasi32.callPackage: the
# default rust toolchain has no wasm32-wasip1 std. Upstream publishes no releases and commits no
# Cargo.lock, so the lock file next to this file was made with
# `cargo generate-lockfile` in a checkout of `rev`.
# To update: set `rev`, regenerate Cargo.lock, replace `hash` with
# lib.fakeHash, rebuild and copy in the reported hash.
rustPlatform.buildRustPackage {
  pname = "zessionizer";
  version = "0.1.0-unstable-2026-05-22";

  src = fetchFromGitHub {
    owner = "obaranek";
    repo = "zessionizer";
    rev = "a2d6602d6cd0a64132123834f03bef664f6cf433";
    hash = "sha256-wbmvqpAvAbzDSAywO9vyvilewIwyBWzJmLDTbgB20bU=";
  };

  # rustc's wasm32-wasip1 target speaks wasm-ld flags, which the clang
  # wrapper nixpkgs sets as linker rejects. Link with wasm-ld directly.
  preBuild = ''
    export RUSTFLAGS="''${RUSTFLAGS:-} -C linker=${buildPackages.lld}/bin/wasm-ld"
  '';

  cargoLock.lockFile = ./Cargo.lock;
  postPatch = ''
    ln -s ${./Cargo.lock} Cargo.lock
  '';

  # cargo installs the plugin as $out/bin/zessionizer.wasm; move it to a
  # data path, it is not an executable.
  postInstall = ''
    mkdir -p $out/share/zellij/plugins
    mv $out/bin/zessionizer.wasm $out/share/zellij/plugins/
    rmdir $out/bin
  '';

  doCheck = false;

  meta = {
    description = "Zellij project session manager plugin with fuzzy search and frecency ranking";
    homepage = "https://github.com/obaranek/zessionizer";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
