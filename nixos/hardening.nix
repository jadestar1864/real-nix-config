{
  lib,
  system,
  ...
}: {
  systemd.tmpfiles.settings."restricthome"."/home/*".Z.mode = "~0700";

  boot.kernelParams = [
    "slab_nomerge"
    "init_on_alloc=1"
    "init_on_free=1"
    "page_alloc.shuffle=1"
    "debugfs=off"
  ]
  ++
  lib.optionals (system == "x86_64-linux") [
    "vsyscall=none"
  ];
}
