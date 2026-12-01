{ nvf }:
{
  # a function for creating nvf
  nvfFN =
    pkgs:
    (nvf.lib.neovimConfiguration {
      inherit pkgs;
      modules = [ ./nvf-configuration.nix ];
    }).neovim;
}
