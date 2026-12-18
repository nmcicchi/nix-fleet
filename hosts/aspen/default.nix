{ self, loadModules, ... }: {
  imports = [
    (self + /modules/server/ai)
    (self + /modules/server/shared)
  ]
  ++ loadModules ./.;
}
