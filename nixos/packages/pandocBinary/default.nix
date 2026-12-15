{
  stdenv,
  lib,
  fetchurl,
  makeWrapper,
}:
stdenv.mkDerivation (final: {
  pname = "pandocBinary";
  version = "3.14";
  src = fetchurl {
    url = "https://github.com/jgm/pandoc/releases/download/${final.version}/pandoc-${final.version}-linux-amd64.tar.gz";
    sha256 = "c5f4720cdefb3f7bdc5d07202ef579feef0d1370773c873804dd8fdaa8c4f1b8";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    mkdir -p $out/bin
    cp -r * $out/
  '';

  meta = with lib; {
      description = "Pandoc ${final.version} binary distribution";
      homepage = "https://pandoc.org";
      license = licenses.gpl3Plus;
      platforms = platforms.linux;
      mainProgram = "pandoc";
    };
})
