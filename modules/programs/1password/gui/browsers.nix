{ lib, ... }:
{
  profiles.pc = {
    module = {
      environment.etc = {
        "1password/custom_allowed_browsers" = {
          text = ''
            ardia
          '';
          mode = "0755";
        };
      };
    };
    homeModule =
      { osConfig, ... }:
      {
        xdg.dataFile."ardia-gpui/Chromium/NativeMessagingHosts/com.1password.1password.json".text =
          lib.toJSON
            {
              name = "com.1password.1password";
              description = "1Password BrowserSupport";
              path = "${osConfig.security.wrapperDir}/1Password-BrowserSupport";
              type = "stdio";
              allowed_origins = [
                "chrome-extension://hjlinigoblmkhjejkmbegnoaljkphmgo/"
                "chrome-extension://bkpbhnjcbehoklfkljkkbbmipaphipgl/"
                "chrome-extension://gejiddohjgogedgjnonbofjigllpkmbf/"
                "chrome-extension://khgocmkkpikpnmmkgmdnfckapcdkgfaf/"
                "chrome-extension://aeblfdkhhhdcdjpifhhbdiojplfjncoa/"
                "chrome-extension://dppgmdbiimibapkepcbdbmkaabgiofem/"
              ];
            };
      };
  };
}
