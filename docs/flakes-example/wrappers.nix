{ pkgs, adios, adios-wrappers }:
let
  root = {
    modules = adios.lib.inject [
      adios-wrappers
      # wrappers dir doesn't exist yet - add that yourself with your own
      # injections (see the usage docs)
      (adios.lib.importModules { directory = ./wrappers; })
      {
        # inject our value of pkgs in as the value
        nixpkgs.pkgs.default = pkgs;
      }
    ];
  };
  tree = adios.eval root;
in
# expose an attrset where each module's name is keyed to its evaluated result:
# in this case, the wrapped derivation
builtins.mapAttrs (_: module: module.result) tree.modules
