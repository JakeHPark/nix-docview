{
  pkgs,
  docview-src,
  systems,
}:
let
  inherit (pkgs) lib qt6;
  release = lib.importJSON ./release.json;
  system = pkgs.stdenv.hostPlatform.system;

  installAssets = desktopFile: icon: ''
    install -Dm644 "${desktopFile}" "$out/share/applications/docview.desktop"
    substituteInPlace "$out/share/applications/docview.desktop" \
      --replace-fail 'Exec=docview ' "Exec=$out/bin/docview "
    install -Dm644 "${icon}" "$out/share/icons/hicolor/scalable/apps/docview.svg"
    install -Dm644 LICENSE "$out/share/licenses/docview/LICENSE"
  '';

  common = {
    buildInputs = [
      pkgs.poppler_gi
      qt6.qtbase
      qt6.qtdeclarative
      qt6.qtwayland
      qt6.qtwebengine
    ];
    # docview loads Qt WebEngine on demand for HTML documents.
    qtWrapperArgs = [
      "--prefix"
      "LD_LIBRARY_PATH"
      ":"
      (lib.makeLibraryPath [ qt6.qtwebengine ])
    ];
    meta = {
      description = "Fast, low-memory PDF and HTML viewer for Linux";
      homepage = "https://github.com/ahaan-shah/docview";
      license = lib.licenses.mit;
      platforms = systems;
      mainProgram = "docview";
    };
  };
in
{
  docview = pkgs.stdenv.mkDerivation (
    common
    // {
      pname = "docview";
      version = lib.removePrefix "v" release.tag;
      src = pkgs.fetchurl {
        url = "https://github.com/ahaan-shah/docview/releases/download/${release.tag}/docview-${release.tag}-${system}.tar.gz";
        hash = release.hashes.${system};
      };
      nativeBuildInputs = [
        pkgs.autoPatchelfHook
        qt6.wrapQtAppsHook
      ];
      buildInputs = common.buildInputs ++ [ pkgs.stdenv.cc.cc.lib ];
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        install -Dm755 docview "$out/bin/docview"
        ${installAssets "docview.desktop" "docview.svg"}
        runHook postInstall
      '';
    }
  );

  docview-unstable = pkgs.rustPlatform.buildRustPackage (
    finalAttrs:
    let
      upstreamVersion = (lib.importTOML "${finalAttrs.src}/Cargo.toml").package.version;
      date = lib.substring 0 8 docview-src.lastModifiedDate;
    in
    common
    // {
      pname = "docview-unstable";
      version = "${upstreamVersion}-unstable-${date}-${docview-src.shortRev}";
      src = docview-src;
      cargoLock.lockFile = "${finalAttrs.src}/Cargo.lock";
      nativeBuildInputs = [
        pkgs.pkg-config
        qt6.qtbase
        qt6.wrapQtAppsHook
      ];
      checkInputs = [ pkgs.pango ];
      postInstall = installAssets "packaging/docview.desktop" "logos/pdf-viewer-blue.svg";
    }
  );
}
