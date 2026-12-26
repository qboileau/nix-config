{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wayland,
  libxkbcommon,
  libGL,
  libx11,
  libxcursor,
  libxrandr,
  libxi,
}:

let
  # winit/glutin dlopen these at runtime instead of linking them.
  runtimeLibs = [ wayland libxkbcommon libGL libx11 libxcursor libxrandr libxi ];
in
rustPlatform.buildRustPackage rec {
  pname = "steamless-controller";
  version = "1.25.4";

  src = fetchFromGitHub {
    owner = "Punjudge";
    repo = "Steamless-Controller-Linux";
    tag = "v${version}";
    hash = "sha256-cAjaUcAwwTZ1Bn7zBxB1EFjkRReaa7VuriGWtKkVaUI=";
  };

  cargoHash = "sha256-fLW7LHjU9nrdZuIpFkPngB0h/B/aO5al31V/mKx+vkg=";

  nativeBuildInputs = [ pkg-config ];

  postInstall = ''
    install -Dm644 packaging/steamless-controller.desktop -t $out/share/applications
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} $out/bin/steamless-controller
  '';

  meta = {
    description = "Use a Steam Controller as a standard gamepad on Linux without Steam";
    homepage = "https://github.com/Punjudge/Steamless-Controller-Linux";
    changelog = "https://github.com/Punjudge/Steamless-Controller-Linux/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "steamless-controller";
    platforms = lib.platforms.linux;
  };
}
