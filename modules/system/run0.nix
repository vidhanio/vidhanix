_: {
  profiles.base.module =
    { config, ... }:
    {
      security = {
        sudo.enable = false;
        run0 = {
          enable = true;
          sudo-shim.enable = true;
          persistentAuth = {
            enable = true;
            enableRemote = true;
          };
        };
        polkit = {
          enable = true;
          extraConfig = ''
            // deploy-rs runs `run0 --user root` over SSH. run0 authorizes this
            // action, so allow it for remote sessions of the primary user.
            polkit.addRule(function(action, subject) {
              if (action.id == "org.freedesktop.systemd1.manage-units" &&
                  subject.user == "${config.users.primaryUser}" &&
                  !subject.local) {
                return polkit.Result.YES;
              }
            });
          '';
        };
      };
    };
}
