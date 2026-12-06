{ pkgs, ... }:
let
  shareDir = "/home/bernie/vm-share";
in
{
  services.samba = {
    enable = true;
    openFirewall = false;
    nmbd.enable = false;
    winbindd.enable = false;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "NixOS VM Share";
        "security" = "user";
        "map to guest" = "never";
        "server min protocol" = "SMB2_10";
        "interfaces" = "lo virbr0";
        "bind interfaces only" = "yes";
        "hosts allow" = "192.168.122.0/24 127.0.0.1";
        "hosts deny" = "0.0.0.0/0";
        "invalid users" = [ "root" ];
        "passwd program" = "/run/wrappers/bin/passwd %u";
      };
      "vm-share" = {
        path = shareDir;
        comment = "Windows 11 VM shared folder";
        browseable = "yes";
        "read only" = "no";
        "valid users" = "bernie";
        "force user" = "bernie";
        "force group" = "users";
        "create mask" = "0664";
        "directory mask" = "0775";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d ${shareDir} 0775 bernie users -"
  ];

  networking.firewall.interfaces.virbr0 = {
    allowedTCPPorts = [ 139 445 ];
    allowedUDPPorts = [ 137 138 ];
  };
}
