# This is for repl development only - ignore as a user
#
# If you're trying to add a module and want to test it, use this command when
# entering the repl:
#
# nix repl --expr '{ wrappers = import ./dev/repl.nix; }'
let
  flake = builtins.getFlake (toString ../.);
  sources = import ./npins;
  inherit (flake) inputs outputs;
  inherit (inputs.adios) adios;

  tree = adios.eval {
    modules = adios.lib.inject [
      outputs.wrapperModules
      {
        nixpkgs.options.pkgs.default = import sources.nixpkgs {};
      }
    ];
  };
in
tree.modules
