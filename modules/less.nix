{ types, promise, assertions, ... }:
{
  inputs = {
    mkWrapper.from = { parent }: parent.mkWrapper;
    nixpkgs.from = { parent }: parent.nixpkgs;
  };

  options = {
    flags = {
      type = types.listOf types.string;
      description = ''
        Flags to be automatically appended when running less.

        See the [documentation](https://man7.org/linux/man-pages/man1/less.1.html#:~:text=OPTIONS,-top) for valid options.

        Disjoint with the `configFile` option.
      '';
    };

    # TODO: add rfc42 variants of the #command and #line-edit sections
    configFile = {
      type = types.pathLike;
      description = ''
        `lesskey` file to be injected into the wrapped package.

        This file doesn't just contain keybinds, but can also set flags with the
        `#env` section.

        See the [documentation](https://man7.org/linux/man-pages/man1/lesskey.1.html) for valid options.

        Disjoint with the `flags` option.
      '';
    };

    package = {
      type = types.derivation;
      default = promise ({ inputs }: inputs.nixpkgs.pkgs.less);
      description = "The less package to be wrapped.";
    };
  };

  assertions = [
    (assertions.disjoint "flags" "configFile")
  ];

  inputs.mkWrapper.options = promise (
    { options }:
    let
      inherit (builtins) concatStringsSep;
    in {
      inherit (options) package;
      environment = {
        LESS = if options ? flags then concatStringsSep " " options.flags else null;
        LESSKEYIN = options.configFile or null;
      };
    }
  );

  result = promise ({ results }: results.mkWrapper);

  meta = {
    maintainers = [ "llakala" ];
  };
}
