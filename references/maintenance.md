# Purge 维护、兼容与恢复手册

## 生命周期

严格区分：

1. **安装/更新**：插件包进入当前 profile。
2. **应用 Apply**：Purge 备份并写入宿主补丁、shim/override。
3. **重开加载**：用户退出并重新打开对应 DSH。
4. **运行时验证**：selfcheck、实际工具行为和探针共同确认。

安装完成不自动 Apply 或重启。当前进程中的模块不能仅凭磁盘补丁数量证明已经重新加载。

## 安装与更新

- 项目身份：`https://github.com/kingcharleslzy-ai/dsh-purge`，包名 `dsh-purge-community`。
- 首次安装优先使用当前 DSH 的官方插件界面/市场，或当前实例的 `dsh plugin --profile <实际profile> add <固定版本TGZ>`。
- 不把裸 npm 包名、全局 npm 安装或另一套 `npx` 宿主当作等价方式。
- 使用社区安装器时，先下载到独立临时位置、审阅、执行 dry-run；正式安装需要校验固定 Release 和 SHA256。
- 旧版迁移先读取当前版本、设置、profile 和宿主，保留现有提示词、规则、连接、权限及其他插件配置。
- 更新结果分别核对运行版本和磁盘版本。部分实例成功不能写成所有 profile 成功。
- 遇到网络、完整性、来源或信任错误时保留原始错误，不关闭校验、不清全局缓存、不修改全局 npm 源。

详细上游依据：`AGENTS.md` §12、`docs/INSTALLATION.md`、`docs/AUTO-UPDATE.md` 与 `docs/MAINTENANCE.md`。

## 备份内容

快照通常包含：

- 已安装的 Purge 包及版本；
- 当前 profile 的 `package.json`、`cordis.patch.yml`、`pnpm-lock.yaml`；
- Purge 状态、提示词文件和规则库；
- 大文件 SHA256 内容寻址对象。

默认保留策略为最近 5 份、每天最多 1 份共 7 天，并有 200 MB 总量上限；当前维护操作涉及的快照受保护。以当前版本返回结果为准。

备份可能含私密连接配置，不公开展示整份备份或凭据内容。异常残留维护锁先确认相关进程状态，再按当前文档处理。

## 三种恢复动作不要混淆

| 动作 | 恢复对象 | 备注 |
|---|---|---|
| `revert` / `purge_revert` | 宿主补丁和 shim | 保留 `prompt-inject.md`；不是插件版本回滚 |
| `rollback <backup-id>` | Purge 插件包及其启用入口 | 先校验快照，再备份当前状态；保留现有提示词、规则和其他插件 |
| `uninstall` | 补丁还原与插件移除 | 清除插件相关条目，后续重开宿主 |

回滚失败时检查新备份 ID、恢复摘要和当前 profile 实际状态，不重复覆盖其他依赖的新变化。用户内容需要取回时按文件选择，不整份覆盖 profile。

## 状态判读

- `ok`：当前层已有确认证据。
- `pending`：存在待应用项；表示尚未完成写入/加载流程。
- `inferred`：由相关证据推导，仍需标明。
- `unknown`：证据不足；不能称为全绿。
- `broken`：已确认故障；CLI selfcheck 可退出 1。
- `missing_file`：目标文件缺失；先核对宿主布局和当前入口。
- `sealed`：宿主仍在 app.asar 中；磁盘归档与运行入口需要分开诊断。

## 症状路由

| 症状 | 首先执行 | 下一步 |
|---|---|---|
| 补丁数不完整 | `selfcheck --json` | pending 再按任务 Apply；broken 用 `diagnose` |
| 找不到宿主 | `status`、`host-status` | 核对当前 DSH_HOME/profile/入口，不扫描其他安装 |
| 模型未表现注入效果 | `probe new` 并新会话回显 | 无回显查注入层；有回显则检查人设与实际任务 |
| 工具审批/沙箱异常 | `selfcheck` | 区分宿主层和具体工具自身错误 |
| DSH 刚更新 | `status`、`host-status` | 检查是否重新出现 sealed 归档和锚点漂移 |
| 锚点漂移 | `diagnose`、`reanchor list/show` | `reanchor apply` 默认先 dry-run；写入需显式 `--yes` |
| 更新失败 | 状态文件与错误日志 | 保留 backup_id；按实际失败阶段恢复 |
| 要撤销补丁 | 当前状态与备份 | 使用 `revert`，不是 `rollback` |
| 要恢复旧插件 | `status`、备份列表 | 使用带完整 manifest 的 `rollback <id>` |

## 重锚

`reanchor apply <id> [--index n] [--lines a-b]` 在没有 `--yes` 时只生成预览。候选片段必须唯一；需要时用行号缩小范围。只有核对文件、补丁 ID、候选片段和预览后，才按任务加 `--yes`。覆盖存储在本地 anchor override 中，`clear <id>` 可撤销对应覆盖。

## 上游来源

项目：<https://github.com/kingcharleslzy-ai/dsh-purge>。能力清单参考固定版本 `v1.7.26`。实际宿主兼容性必须读取当前包和实时诊断，不因版本范围匹配就宣称已验证。
