{
  stdenvNoCC,
  fetchurl,
  modpack-id,
  modpack-version-id,
  modpack-version,
  installer-hash,
  output-hash,
}:
stdenvNoCC.mkDerivation {
  pname = "ftb-modpack-${modpack-id}";
  version = modpack-version;

  src = fetchurl {
    url = "https://api.feed-the-beast.com/v1/modpacks/public/modpack/${modpack-id}/${modpack-version-id}/server/linux";
    hash = installer-hash;
    executable = true;
  };

  dontUnpack = true;
  outputHashAlgo = "sha256";
  outputHashMode = "recursive";
  outputHash = output-hash;

  buildPhase = ''
    mkdir modpack
    $src -pack ${modpack-id} -version ${modpack-version-id} -auto -just-files -accept-eula -no-colours -dir ./modpack
  '';

  installPhase = ''
    mkdir $out
    cp -r ./modpack/* $out/
  '';
}
