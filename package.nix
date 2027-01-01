{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/FiveNightsAtFreddys4HalloweenEdition".
  # null: ~/.local/share/five-nights-at-freddys-4-halloween-edition
, gameFolder ? null
}:

let
  # Two small Windows programs that are loaded with the game, see the folder mouse
  helper = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "five-nights-at-freddys-4-halloween-edition-helper";
    src = ./mouse;
    buildPhase = ''
      $CC -O2 -Wall -Wextra -static -o start.exe start.c
      $CC -O2 -Wall -Wextra -static -shared -o mouse.dll mouse.c
    '';
    installPhase = "install -Dm644 -t $out start.exe mouse.dll";
  };

  wrapperArgs = [
    "--set" "FIVENIGHTSATFREDDYS4HALLOWEENEDITION_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FIVENIGHTSATFREDDYS4HALLOWEENEDITION_DIR="''${FIVENIGHTSATFREDDYS4HALLOWEENEDITION_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "five-nights-at-freddys-4-halloween-edition";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./five-nights-at-freddys-4-halloween-edition ./icon.png ./mouse ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "five-nights-at-freddys-4-halloween-edition";
      desktopName = "Five Nights at Freddy's 4 Halloween Edition";
      comment = "The fourth part, dressed up for Halloween";
      exec = "five-nights-at-freddys-4-halloween-edition";
      icon = "five-nights-at-freddys-4-halloween-edition";
      categories = [ "Game" ];
      startupWMClass = "five nights at freddy's 4 halloween edition.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 five-nights-at-freddys-4-halloween-edition $out/bin/five-nights-at-freddys-4-halloween-edition
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/five-nights-at-freddys-4-halloween-edition.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/five-nights-at-freddys-4-halloween-edition ${lib.escapeShellArgs wrapperArgs} --set FIVENIGHTSATFREDDYS4HALLOWEENEDITION_HELPER ${helper}
  '';

  meta = {
    description = "Setup and launcher for Five Nights at Freddy's 4 Halloween Edition (2015) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/five-nights-at-freddys-4-halloween-edition";
    license = lib.licenses.mit;
    mainProgram = "five-nights-at-freddys-4-halloween-edition";
    platforms = [ "x86_64-linux" ];
  };
}
