# chroncal：终端日历、待办与日志管理器。
{ config, inputs, lib, pkgs, ... }:
let
  cfg = config.programs.chroncal;

  # chroncal 的 AUDIO 告警写死了 /usr/share/sounds/...，NixOS 下不存在。
  # 把内置系统提示音替换成 sound-theme-freedesktop 的 store 路径。
  chroncal = inputs.chroncal.packages.${pkgs.stdenv.hostPlatform.system}.chroncal.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace internal/notify/notify.go \
        --replace-fail "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga" \
        "${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"
    '';
  });
in
{
  imports = [ inputs.chroncal.homeModules.default ];

  programs.chroncal = {
    enable = true;
    package = chroncal;
  };

  # 官方 `chroncal service install` 会写用户级 unit；这里改为声明式管理。
  # 定时器每分钟执行一次 alarm check，并顺带按配置同步 CalDAV。
  systemd.user.services.chroncal-alarm = {
    Unit = {
      Description = "chroncal alarm check";
      After = [ "default.target" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${cfg.package}/bin/chroncal service run";

      # 告警发声依赖 paplay/aplay（AUDIO）或 pw-play（蜂鸣回退），
      # 通知回退依赖 notify-send；显式补进服务 PATH。
      Environment = [
        "PATH=${
          lib.makeBinPath (with pkgs; [
            pulseaudio
            pipewire
            alsa-utils
            libnotify
          ])
        }:/run/current-system/sw/bin"
      ];
    };
  };

  systemd.user.timers.chroncal-alarm = {
    Unit.Description = "chroncal alarm timer";
    Timer = {
      OnCalendar = "*-*-* *:*:00";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
