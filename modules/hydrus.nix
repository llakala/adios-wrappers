{ types, promise, ... }:
{
  inputs = {
    mkWrapper.from = { parent }: parent.mkWrapper;
    nixpkgs.from = { parent }: parent.nixpkgs;
  };

  options = {
    clientFlags = {
      type = types.listOf types.string;
      description = ''
        List of hydrus-client flags to pass to hydrus client on startup.

        Note that paths passed to db_dir/temp_dir should be writable (not in the nix store)

        See the [documentation](https://hydrusnetwork.github.io/hydrus/launch_arguments.html) for valid syntax and formatting of the related flags.
      '';
    };
    serverFlags = {
      type = types.listOf types.string;
      description = ''
        List of hydrus-server flags to pass to hydrus server on startup.

        These flags only apply to hydrus-server, and are not required for basic client-only use, see [this page](https://hydrusnetwork.github.io/hydrus/youDontWantTheServer.html).

        Note that paths passed to db_dir/temp_dir should be writable (not in the nix store)

        See the [documentation](https://hydrusnetwork.github.io/hydrus/launch_arguments.html) for valid syntax and formatting of the related flags.
      '';
    };

    package = {
      type = types.derivation;
      default = promise ({ inputs }: inputs.nixpkgs.pkgs.hydrus);
      description = "The hydrus package to be wrapped.";
    };
  };

  inputs.mkWrapper.options = promise (
    { options }:
    let
      inherit (builtins) concatStringsSep;
      mapFlags = flags: concatStringsSep " " (map (flag: "--add-flag \"${flag}\"") flags);
    in {
      inherit (options) package;
      binaryName = "hydrus-client";
      flags = if options ? clientFlags then options.clientFlags else [];
      postWrap =
        if options ? serverFlags then
          ''
            wrapProgram $out/bin/hydrus-server ${mapFlags options.serverFlags}
          ''
        else
          "";
    }
  );

  result = promise ({ results }: results.mkWrapper);

  meta = {
    maintainers = [];
  };
}
