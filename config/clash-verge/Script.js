// Clash Verge per-profile script（profile 自身的增强脚本，最后执行，能覆盖订阅值）。
// 本机没有可用的公网 IPv6，且代理节点不支持 IPv6 出站，强制只解析/使用 IPv4。
function main(config, profileName) {
  config.ipv6 = false;
  if (config.dns) {
    config.dns.ipv6 = false;
  }
  return config;
}
