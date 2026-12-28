{
  lib,
  username,
  rootDomain,
  hostName,
  systemInfo,
  ...
}:

{
  nix = {
    distributedBuilds = true;
    buildMachines =
      let
        builders = lib.attrNames (
          lib.filterAttrs (
            name: info: name != hostName && builtins.elem "compute" info.groups
          ) systemInfo
        );
      in
      lib.imap0 (_idx: builder: {
        hostName = "${builder}.${rootDomain}";
        systems = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        protocol = "ssh-ng";
        sshUser = username;

        maxJobs = 16;
        speedFactor = 1;

        supportedFeatures = [
          "kvm"
          "big-parallel"
          "nixos-test"
          "benchmark"
        ];
        mandatoryFeatures = [ ];
      }) builders;
  };
}
