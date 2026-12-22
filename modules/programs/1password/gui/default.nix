{
  profiles.pc = {
    module =
      { config, ... }:
      {
        programs._1password-gui = {
          enable = true;
          polkitPolicyOwners = [ config.users.primaryUser ];
        };
      };
    homeModule = {
      persist.directories = [ ".config/1Password" ];
    };
  };
}
