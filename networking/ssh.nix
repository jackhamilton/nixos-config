{ ... }:
{
  services.openssh.enable = true;
  users.users.jack.openssh.authorizedKeys.keys = import ./authorized-client-keys.nix;
}
