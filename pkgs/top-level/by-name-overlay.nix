baseDirectory: final:
let
  inherit (final) lib;

  namesForShard =
    shard: type:
    if type != "directory" then
      [ ]
    else
      map
        (name: {
          inherit name;
          value = baseDirectory + "/${shard}/${name}/package.nix";
        })
        (builtins.attrNames (builtins.readDir (baseDirectory + "/${shard}")));

  packageFiles = builtins.listToAttrs (
    builtins.concatLists (
      lib.mapAttrsToList namesForShard (builtins.readDir baseDirectory)
    )
  );
in
_: lib.mapAttrs (_: lib.flip final.callPackage { }) packageFiles
