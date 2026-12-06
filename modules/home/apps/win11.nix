# fuzzel 中的 Windows 11 虚拟机入口：启动并连接 SPICE 控制台。
{ ... }:
{
  xdg.desktopEntries."win11" = {
    name = "Windows 11 (KVM)";
    comment = "启动并连接 Windows 11 虚拟机";
    exec = "win11-vm-open";
    icon = "virt-manager";
    terminal = false;
    type = "Application";
    categories = [ "System" ];
  };
}
