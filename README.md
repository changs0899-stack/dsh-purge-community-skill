# DSH Purge Community Operator Skill

Alpha 0.1.0 — 面向 DeepSeek Harness 的 Purge Community 操作与验证技能。

这是一个 **Skill 编排层**：把自然语言任务映射到当前 DSH 中实际存在的 Purge 原生工具、Community CLI、聊天命令或面板，并保留退出码、状态和证据。它不会用 Markdown 重新实现宿主补丁，也不是 Claude Code 插件。

## 能力

- 状态、自检、宿主布局、锚点诊断与重锚流程；
- Apply、Revert、Rollback、Uninstall 和备份维护的任务路由；
- 提示词注入、分层排除、强化段、规则集和官方 Skill 管理；
- 预设、重试、分解交付、续跑和更新偏好；
- 安装、迁移、更新、快照、清理、恢复与故障诊断；
- 64 个 RedTeam 模型工具和 23 个随包演练技能的能力目录。

完整命令见 [`references/commands.md`](references/commands.md)，演练台目录见 [`references/redteam.md`](references/redteam.md)。

## 前置条件

- DeepSeek Harness；
- 需要真实操作时，当前 profile 已安装并加载 `dsh-purge-community`；
- 独立 CLI 操作需要与当前实例兼容的 Node；
- RedTeam 工具还需要当前预设实际注册相应工具和依赖。

仅复制本 Skill 不会安装 Purge，也不会自动应用宿主补丁。

## 安装 Skill

将整个目录复制到目标项目的：

```text
<PROJECT>/.dsh/skills/dsh-purge-community/
```

目录中应直接包含 `SKILL.md` 和 `references/`。启动新会话或由宿主刷新技能目录后调用。

本包面向 DSH，不需要复制到 Claude 的 `.claude` 目录。

## 使用示例

```text
用 dsh-purge-community 查看当前状态
```

```text
用 dsh-purge-community 做完整自检，解释每一层并保留未确认项
```

```text
用 dsh-purge-community 查看备份占用和可回滚版本
```

```text
用 dsh-purge-community 列出 RedTeam 工具，并检查当前会话实际可用项
```

Apply、Revert、Rollback、Prune、Uninstall、重锚写入和重启只应在对应明确任务中执行；加载 Skill 本身不触发这些动作。

## 独立 CLI 实例选择

直接通过 Node 启动 `bin/community.js` 时，应显式选择当前实例：

```powershell
$env:DSH_HOME = '<DSH_HOME>'
$env:DSH_BASE = '<DSH_AI_BASE>'
$env:PURGE_PROFILE_DIR = '<PROFILE_DIR>'
$PurgeCli = Join-Path $env:PURGE_PROFILE_DIR 'node_modules\dsh-purge-community\bin\community.js'
node $PurgeCli status
```

省略实例选择时可能出现 `host_selection: unresolved`，这不等于插件未安装。不要使用 backups 中的副本作为维护 CLI。

## 测试状态

已实际完成：

- DSH 技能加载；
- 原生 `purge_status` 调用；
- 14 项 Community CLI 只读回归，14/14 返回有效 JSON；
- 64 个 RedTeam 工具与 23 个随包技能的静态覆盖检查。

测试时宿主自检为 `unknown`，不是全绿：一个权限选择层未确认，独立 CLI 对当前运行入口报告 `unknown_runtime`。因此本包按 **alpha** 发布。

详见 [`TESTING.md`](TESTING.md)。

## 目录

```text
dsh-purge-community-skill/
├─ SKILL.md
├─ README.md
├─ TESTING.md
├─ NOTICE.md
├─ UPSTREAM-LICENSE
├─ references/
│  ├─ commands.md
│  ├─ maintenance.md
│  └─ redteam.md
└─ tests/
   ├─ read-only.ps1
   └─ validate-structure.cjs
```

## 上游与许可

能力清单和命令语义参考 [`kingcharleslzy-ai/dsh-purge`](https://github.com/kingcharleslzy-ai/dsh-purge) `v1.7.26`。上游 MIT 许可保留在 `UPSTREAM-LICENSE`。本包不包含上游插件完整实现、宿主补丁、备份或用户日志。
