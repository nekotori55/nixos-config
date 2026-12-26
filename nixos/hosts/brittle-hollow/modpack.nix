{
  stdenvNoCC,
  fetchurl,
  lib,
}: let
  pack-id = "135";
  version-id = "100634";
  dversion = version-id;
in
  stdenvNoCC.mkDerivation rec {
    pname = "ftb-modpack-${pack-id}";
    version = version-id;

    src = fetchurl {
      url = "https://api.feed-the-beast.com/v1/modpacks/public/modpack/${pack-id}/${version-id}/server/linux";
      hash = "sha256-z0c88MtA3HOKTeJml/88NQgfo+oM34b0Cl9UCGFt4ZY=";
      executable = true;
      # downloadToTemp = true;
    };

    dontUnpack = true;
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
    outputHash = "sha256-eZAUSCM05i7ojdWpZKIH1H6l6Q1OZgLZ783lUWUQWFg=";

    buildPhase = ''
      mkdir modpack
      $src -pack ${pack-id} -version ${dversion} -auto -just-files -accept-eula -no-colours -dir ./modpack
    '';

    installPhase = ''
      mkdir $out
      cp -r ./modpack/* $out/
    '';
  }
