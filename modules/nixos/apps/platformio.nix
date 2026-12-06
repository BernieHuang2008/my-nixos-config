{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.platformio ];

  services.udev.packages = [ pkgs.platformio-core.udev ];
}
