# 引导加载器：EFI 挂载点 + Limine。
{ pkgs, ... }:
{
  boot.loader.efi.efiSysMountPoint = "/efi";
  boot.loader.efi.canTouchEfiVariables = true;

  # limine BootLoader
  boot.loader.limine = {
    enable = true;
    maxGenerations = 5;

    # Secure Boot
    secureBoot.enable = true;
    enableEditor = false;
  };

  # Secure Boot
  environment.systemPackages = with pkgs; [ sbctl ];
}
