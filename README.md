# orca-bots

Orca bot 舰队：大管家总入口 + 4 专职 bot。单一接口——主人只跟大管家说话，专职 bot 的问题和结果都经大管家汇总。

| Bot | 职责 | 关键规矩 |
|---|---|---|
| 大管家 | 总入口：拆活、派单、追进度、汇总回报 | 危险操作先问主人；单一接口 |
| 运维 | k8s / Terraform / CI/CD | 只读随便查，变更须主人批 |
| 开发 | Go / Node / Python 写码修 bug | 跑测试验证，push 须主人批 |
| 审查 | PR / diff 审查 | 只读，问题清单按严重度 |
| 秘书 | 飞书日程 / 待办 / 纪要 / 邮件 | 对外发送先给主人看草稿 |
| 仓库维护 | 本地 SOUL 进化脱敏后同步本 repo | 隐私门禁宁停勿漏；模糊变更扣住问主人 |

通信拓扑：

```
主人 ⇄ 大管家 ⇄ 运维 / 开发 / 审查 / 秘书 / 仓库维护
```

## 在新机器上安装

Orca 规则：**bot 只能主人亲手建**（bot 不能建 bot）。所以分两步：

1. 在 Orca UI（Bots → New Bot）建 6 个 bot，名字必须完全一致：
   `大管家`、`运维`、`开发`、`审查`、`秘书`、`仓库维护`。Agent 选 claude。用途随便填，SOUL 会被本 repo 覆盖。
2. 克隆并安装：

```bash
git clone git@github.com:lic17/orca-bots.git
cd orca-bots
./install.sh
```

install.sh 按名字匹配 `~/.orca/bots/*/bot.json`，把 SOUL.md（和 skills/，如有）覆盖进对应 bot 文件夹。缺哪个 bot 会提示先建。

自定义 bots 目录：`ORCA_BOTS_HOME=/path/to/bots ./install.sh`

## 同步更新

**自动**：仓库维护 bot 每天定时跑（Orca automation，precheck 用 `scripts/needs-sync.sh` 判有无进化，无变化跳过）。流程：diff → 分类（通用/机器专属/敏感）→ 脱敏 → `scripts/privacy-scan.sh` 门禁 → 干净通用变更自动 push，模糊/敏感/结构性变更扣住经大管家问主人。处理完更新本地快照。

**手动**：改了某个 bot 的 SOUL，把 `~/.orca/bots/<folder>/SOUL.md` 拷回本 repo 对应目录，**先脱敏**（去掉本机路径、集群名、公司内部上下文——repo 是公开的），跑 `bash scripts/privacy-scan.sh <文件>` 确认 clean，再 commit + push。别的机器：`git pull && ./install.sh`。

## 隐私门禁

- `scripts/privacy-scan.sh FILE...`：通用泄漏模式（home 路径、私钥、token 前缀、IP、密码赋值）+ 本地黑名单（`~/.config/orca-bots-sync/blocklist.txt`，若存在）。只报 file:line + 类别，不回显命中内容。exit 1 = 禁止发布。
- **公开脚本只放通用模式**。公司名、内部域名等特征串只放本地黑名单，永不进 repo。
- 快照状态 `~/.config/orca-bots-sync/snapshots/` 本地私有，不同步。
- commit message 也过扫描。

## 什么不进 repo

- `bot.json` — 每台机器的 id 不同，Orca 管理。
- `AGENTS.md` / `CLAUDE.md` — Orca 自动写，改了会被覆盖。
- `MEMORY.md` / `memory/` — 机器本地隐私，不同步。

## 依赖

- Orca（含 orca CLI）
- bash、python3（install.sh 解析 bot.json 用）
- 秘书 bot 需要目标机器装好 lark-* skills 并完成飞书授权