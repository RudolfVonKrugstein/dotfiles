{
  lib,
  unstable,
  fetchFromGitHub,
}:

# Not in nixpkgs. Built with the unstable go, same as the rest of the golang
# bundle. To update: bump `version`, replace both hashes with lib.fakeHash,
# rebuild and copy in the reported hashes.
unstable.buildGoModule (final: {
  pname = "gremlins";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "go-gremlins";
    repo = "gremlins";
    tag = "v${final.version}";
    hash = "sha256-lLsyHQ5/hAnclIdnrbmXET4Fj+2++yEhJP3lV8/rGbg=";
  };

  vendorHash = "sha256-1+d8owoGW9NvZTZ1TLmh/FcRsL5p0dIasVL4KbneUQE=";

  subPackages = [ "cmd/gremlins" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${final.version}"
  ];

  meta = {
    description = "Mutation testing tool for Go";
    homepage = "https://github.com/go-gremlins/gremlins";
    license = lib.licenses.asl20;
    mainProgram = "gremlins";
  };
})
