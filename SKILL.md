---
name: dsh-purge-community
description: 统一操作和验证 DSH Purge Community，包括状态自检、补丁应用/还原、提示词与规则、技能管理、预设、重试续跑、备份回滚、更新维护及 RedTeam 演练台。用户提到 Purge、dsh-purge、purge-community、宿主补丁、提示词注入、Purge 面板或演练台时使用。
---

# DSH Purge Community Operator

研发版 0.1.0。将用户的自然语言任务映射到当前 DSH 中实际存在的 Purge 工具、CLI、聊天命令或面板，并交付可核对的状态证据。

## 定位与边界

本 Skill 是**操作编排层**，不是宿主补丁的替代品。它可以直接发起当前宿主支持的操作，但宿主写入、补丁应用、备份和恢复仍由已安装的 Purge 实现。

本 Skill 仅作为当前 DSH 项目技能使用，不是 Claude Code 插件。目标始终是用户正在使用的 DSH 实例，不扫描或操作其他安装。

## 1. 先判断任务类型

- **只读**：status、selfcheck、host-status、diagnose、audit、usage、列表、路径、版本、探针状态、工具目录。
- **运行参数调整**：boost、inject、retry、rewind、patches、preset、规则切换、提示词或技能保存。
- **宿主维护**：安装、更新、迁移、Apply、Revert、Rollback、Prune、Uninstall、重锚写入、重启。

加载本 Skill 本身不触发任何宿主维护。安装、Apply、Revert、Rollback、Prune、Uninstall 和重启只按用户明确提出的对应任务执行，不把“查看状态”扩展成写操作。

## 2. 选择真实执行通道

按以下优先级选择，并始终核验当前版本：

1. **DSH 原生模型工具**：`purge_status`、`purge_apply`、`purge_revert` 存在时优先用于对应任务。`purge_status` 是只读状态入口。
2. **当前 profile 的 Community CLI**：入口路径形式为：
   `<PROFILE_DIR>\node_modules\dsh-purge-community\bin\community.js`
   使用当前实例兼容的 Node 运行。直接 Node 进程要显式继承/设置当前实例的 `DSH_HOME`、`DSH_BASE` 与 `PURGE_PROFILE_DIR`，否则 `host_selection` 可能是 `unresolved`；完整示例见命令参考。每个环境都应重新定位当前 profile，不能使用 backups 或研究副本。
3. **聊天命令**：`/purge`、`/rules`、`/skills`，适用于对应交互入口确实已注册的会话。
4. **Purge 面板**：用于自动更新偏好、注入分层、规则正文编辑等没有等价 CLI 的界面能力。不要用手写 profile 文件冒充面板成功。

`purge-community` 不一定在 PATH 中。优先使用当前 profile 的 `bin/community.js`，避免为寻找命令再安装第二份插件。

本技能的能力清单参考上游 **1.7.26**。执行前读取当前安装包的 `package.json` 和实际命令输出；上游新增能力在当前版本不存在时，标记“当前版本未提供”，不猜测参数。

## 3. 按能力读取参考文件

- 需要状态、补丁、提示词、规则、技能、预设、重试、续跑或 CLI 参数时，读取 [命令与配置矩阵](references/commands.md)。
- 需要安装、更新、备份、回滚、还原、卸载、兼容性或故障诊断时，读取 [维护与恢复手册](references/maintenance.md)。
- 需要演练台、资产、漏洞、证据、攻击链、报告、POC 或随包演练技能时，读取 [RedTeam 能力目录](references/redteam.md)。

只读取与当前任务相关的参考文件。实时工具 schema、CLI 输出和当前面板状态优先于参考文件。

## 4. 执行与验证

1. 明确操作对象：`DSH_HOME`、profile、宿主版本、Purge 包版本和当前入口。
2. 先取得只读基线；维护任务另外记录备份 ID、下载来源及校验结果。
3. 使用选定通道执行，捕获真实退出码和输出。CLI 的 `selfcheck` 在 `broken` 时退出 1，这是诊断结果，不应被改写成成功。
4. 区分四个阶段：**已安装、已写入、已重启加载、运行时探针已送达**。其中任何一个都不能替代另一个。
5. 状态为 `unknown` 或 `inferred` 时如实报告；`pending` 表示待应用，不等于已损坏。
6. 对提示词或预设效果使用新会话和探针/A-B 对照，不在同一历史会话里把语气变化当作证据。

## 5. 交付格式

每次操作后按任务提供：

- 用户目标与实际执行动作；
- 宿主、profile、DSH/Purge 版本；
- 使用的工具、CLI 或面板路径；
- 关键输出、退出码和证据文件；
- `backup_id`（维护任务存在时）；
- 是否需要手动重启或新会话；
- 当前状态、未确认项及可回滚入口。

不把“命令存在”“面板可见”“文件已写入”单独描述成全部功能已经生效。
