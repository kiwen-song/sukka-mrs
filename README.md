# Sukka Reject Base for Mihomo and sing-box

将 [Sukka Reject Base](https://ruleset.skk.moe/Clash/domainset/reject.txt) 广告域名集转换为 Mihomo 的 MRS 和 sing-box 的 SRS 二进制规则。每次构建都会反向转换并逐条比对，校验通过且内容有变化时发布到 [GitHub Releases](https://github.com/kiwen-song/sukka-mrs/releases/latest)。

[下载 reject.mrs](https://github.com/kiwen-song/sukka-mrs/releases/latest/download/reject.mrs) · [下载 reject.srs](https://github.com/kiwen-song/sukka-mrs/releases/latest/download/reject.srs)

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

## 在 sing-box 中使用

以下示例适用于 sing-box 1.14。将规则集和拦截动作分别合并到现有的 `route.rule_set` 和 `route.rules` 中，沿用已配置的默认 HTTP 客户端。两种二进制文件都仅包含上游 TXT 中的域名，`+.example.com` 转换为同时匹配主域名和子域名的 `domain_suffix`。

```json
{
  "route": {
    "rule_set": [
      {
        "type": "remote",
        "tag": "reject_domainset",
        "format": "binary",
        "url": "https://github.com/kiwen-song/sukka-mrs/releases/latest/download/reject.srs",
        "update_interval": "1d"
      }
    ],
    "rules": [
      { "rule_set": "reject_domainset", "action": "reject" }
    ]
  }
}
```

## 构建与验证

GitHub Actions 计划在每天北京时间 11:23 和 23:23 检查更新。若构建失败，原有版本仍可下载。每个版本附带上游 TXT 文件、MRS 和 SRS 文件、来源说明、许可证和 SHA-256 校验清单。

在安装了 Python 3 和 curl 的 x86-64 Linux 或 WSL 上可运行以下命令。

```bash
bash build.sh
(cd dist && sha256sum --check SHA256SUMS)
```

规则来自 [SukkaW/Surge](https://github.com/SukkaW/Surge)，使用 [AGPL 3.0](LICENSE)。转换工具为 [MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) 和 [SagerNet/sing-box](https://github.com/SagerNet/sing-box)。本项目为非官方格式转换。
