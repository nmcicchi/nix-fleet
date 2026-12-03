{
  fleetSettings ? { },
}:
{
  hostname ? null,
  system ? "x86_64-linux",
  pkgsInput,
  overlays ? [ ],
  cudaSupport ? false,
  allowUnfree ? true,
  permittedInsecurePackages ?
    if hostname != null then fleetSettings.${hostname}.permittedInsecurePackages or [ ] else [ ],
}:
import pkgsInput {
  inherit system overlays;
  config = {
    inherit cudaSupport allowUnfree permittedInsecurePackages;
  };
}
