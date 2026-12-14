# Sukka Reject Base for Mihomo

将 [Sukka Reject Base](https://ruleset.skk.moe/Clash/domainset/reject.txt) 广告域名集转换为 Mihomo 的 MRS 二进制规则。每次构建都会反向转换并逐条比对，校验通过且内容有变化时发布到 [GitHub Releases](https://github.com/kiwen-song/sukka-mrs/releases/latest)。

[下载最新的 reject.mrs](https://github.com/kiwen-song/sukka-mrs/releases/latest/download/reject.mrs)

## 在 Mihomo 中使用

将提供者和拦截规则合并到现有配置中。拦截规则应排在需要优先放行的例外之后、通用直连和代理规则之前。

```yaml
rule-providers:
  reject_domainset:
    type: http
    behavior: domain
    format: mrs
    url: https://github.com/kiwen-song/sukka-mrs/releases/latest/download/reject.mrs
    path: ./sukkaw_ruleset/reject_domainset.mrs
    interval: 86400

rules:
  - RULE-SET,reject_domainset,REJECT
```

## 构建与验证

GitHub Actions 计划在每天北京时间 11:23 和 23:23 检查更新。若构建失败，原有版本仍可下载。每个版本附带上游 TXT 文件、MRS 文件、来源说明、许可证和 SHA-256 校验清单。

在 x86-64 Linux 或 WSL 上可运行以下命令。

```bash
bash build.sh
(cd dist && sha256sum --check SHA256SUMS)
```

规则来自 [SukkaW/Surge](https://github.com/SukkaW/Surge)，使用 [AGPL 3.0](LICENSE)。转换工具为 [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo)。本项目为非官方格式转换。
