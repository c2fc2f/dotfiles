{
  clib,
  username,
  rootDomain,
  hostHeader,
  hosts,
  ...
}:

{
  home-manager.users.${username} = {
    accounts.email.accounts.${rootDomain.sld} = {
      enable = true;

      realName = clib.decodeBase64 "U0FHQk9U";
      address = clib.decodeBase64 "YzJmYzJmQHNhZ2JvdC5jb20=";
      primary = true;

      userName = username;

      smtp = {
        host = hosts.${hostHeader}.services.postfix.settings.main.myhostname;
        port = 465;
        tls.enable = true;
      };

      imap = {
        host = hosts.${hostHeader}.services.postfix.settings.main.myhostname;
        port = 993;
        tls.enable = true;
      };

      gpg.key = "42E0E1D10B611208";

      thunderbird.enable = true;
    };
  };
}
