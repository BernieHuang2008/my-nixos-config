# Clash Verge 的“开机自启/静默启动”会和 NixOS 的
# programs.clash-verge.autoStart 打架：登录时启动两个实例，第二个抢内嵌
# 服务端口失败 panic（AddrInUse → SIGABRT），界面就打不开了。
# 这里统一只保留 NixOS 的自启，并强制关闭静默/轻量启动，
# 否则在没有托盘（niri）的会话里窗口永远不显示。
{ lib, pkgs, config, ... }:
let
  home = config.home.homeDirectory;
  vergeYaml = "${home}/.local/share/io.github.clash-verge-rev.clash-verge-rev/verge.yaml";
  duplicateAutostart = "${home}/.config/autostart/Clash Verge.desktop";
in
{
  home.activation.clashVergeGuard = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run rm -f ${lib.escapeShellArg duplicateAutostart}
    if [ -f ${lib.escapeShellArg vergeYaml} ]; then
      run ${pkgs.gnused}/bin/sed -i \
        -e 's/^enable_auto_launch: true/enable_auto_launch: false/' \
        -e 's/^enable_silent_start: true/enable_silent_start: false/' \
        ${lib.escapeShellArg vergeYaml}
    fi
  '';
}
