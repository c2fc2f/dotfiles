{
  lib,
  username,
  hostName,
  systemInfo,
  hosts,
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
        hostName = hosts.${builder}.networking.fqdn;
        systems = [
          hosts.${builder}.nixpkgs.hostPlatform.system
        ]
        ++ hosts.${builder}.boot.binfmt.emulatedSystems;
        protocol = "ssh-ng";
        sshUser = username;

        maxJobs = 16;
        speedFactor = 1;

        supportedFeatures = hosts.${builder}.nix.settings.system-features;
        mandatoryFeatures = [ ];
      }) builders;
  };
}
