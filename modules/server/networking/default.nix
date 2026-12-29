{ rootDomain, ... }:

{
  networking = {
    domain = toString rootDomain;

    firewall.allowPing = false;
  };
}
