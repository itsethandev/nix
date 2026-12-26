{
  stdenv,
  rustc,
  bluez,
  systemd,
}:
stdenv.mkDerivation {
  name = "bluetooth-gamepads";
  src = ./package;
  nativeBuildInputs = [rustc];
  buildInputs = [bluez systemd];
  buildPhase = ''
    $CC -Wall -Wextra -O2 -c linux.c
    compile() {
      rustc --edition=2024 -D warnings -C link-arg=linux.o \
        -C link-arg=-lbluetooth -C link-arg=-lsystemd main.rs "$@"
    }
    compile -O -o gamepadctl
  '';
  doCheck = true;
  checkPhase = ''
    $CC -Wall -Wextra -UNDEBUG check.c -lbluetooth -lsystemd -o check
    ./check
    compile --test -o tests
    ./tests
  '';
  installPhase = "install -Dm755 gamepadctl $out/bin/gamepadctl";
}
