{
  inventory = {
    instances = {
      admin = {
        roles.default = {
          settings.allowedKeys = {
            #"demouser" = "__YOUR_PUBLIC_KEY__";
          };
          tags.all = { };
        };
      };

      user-demouser = {
        module.name = "users";
        roles.default = {
          settings = {
            user = "demouser";
            groups = [
              "wheel"
            ];
          };
          tags.all = { };
        };
      };
    };

    machines = {
      demomachine = { };
    };
  };

  meta = {
    description = "CLAN demo, powered by flake-parts";
    domain = "democlan.local";
    name = "democlan";
  };
}
