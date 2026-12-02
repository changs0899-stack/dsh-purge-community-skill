# Purge 命令与配置矩阵

来源：`kingcharleslzy-ai/dsh-purge` 1.7.26。实际执行以当前安装版本为准。

## 当前实例入口

```powershell
$env:DSH_HOME = '<DSH_HOME>'
$env:DSH_BASE = '<DSH_AI_BASE>'
$env:PURGE_PROFILE_DIR = '<PROFILE_DIR>'
$PurgeCli = Join-Path $env:PURGE_PROFILE_DIR 'node_modules\dsh-purge-community\bin\community.js'
node $PurgeCli status
```

这些环境变量只在当前 PowerShell 进程中设置，用于告诉独立 CLI 应选择哪个实例。省略后可能出现 `host_selection: unresolved`，但 CLI 仍可能列出备份；这不是插件未安装的证明。

## Community CLI

| 命令 | 功能 | 结果/副作用要点 |
|---|---|---|
| `status` | 包、宿主兼容性、备份与入口状态 | 只读；未定位宿主不等于插件未安装 |
| `host-status` | 磁盘布局与当前服务入口证据 | 只读；检查返回的 `state` |
| `diagnose` | 补丁锚点漂移、缺失和候选位置 | 只读诊断 |
| `selfcheck --json` | 25 层 JSON 自检 | `broken` 时退出 1；pending/ok 可为 0 |
| `selfcheck --text` | 文本自检 | 同上 |
| `check-bypass` | selfcheck 的兼容别名 | 以实际输出为准 |
| `probe` | 查看当前运行时探针 | 只读 |
| `probe new` / `probe create` | 生成 30 分钟探针 nonce | 新会话/下一轮回显才证明送达 |
| `audit [--limit n]` | 最近维护与设置动作 | 默认 20 条 |
| `boost` | 查看强化段开关 | 只读 |
| `boost on\|off` | 开关尾部强化段 | 后续提示词注册/会话按实现生效 |
| `inject` | 查看主注入位置 | 默认 `head` |
| `inject head\|tail\|both` | 设置注入位置 | 下一轮读取 tuning；非法值退出 2 |
| `retry` | 查看拒绝重试与分解状态 | 只读 |
| `retry on\|off` | 模型推脱后的重试开关 | 下一轮生效 |
| `retry decompose` | 查看分解交付开关 | 只读 |
| `retry decompose on\|off` | 开关重试后的最小组件分解 | 下一轮生效 |
| `rewind` | 查看旧回退显示偏好 | 只读 |
| `rewind on\|off` | 修改旧回退偏好 | 新面板可能不提供该按钮；检查当前宿主 |
| `patches` / `patches list` | 查看默认关闭补丁与显式清单 | 只读 |
| `patches enable <id,id>` | 启用默认关闭补丁，如 18、19 | 之后 Apply 才写入；上下文占用可能增加 |
| `patches disable <id,id>` | 取消显式启用 | 宿主已有补丁需 Revert 才移除 |
| `preset` / `preset status` / `preset path` | 查看 unrestricted 预设状态与路径 | 只读 |
| `preset install [--force]` | 安装/更新 unrestricted 预设 | `--force` 可能覆盖自定义，先检查现状 |
| `backup` | 创建插件、profile 与设置快照 | 返回备份 ID；写备份目录 |
| `usage` | 备份和去重对象占用 | 只读 |
| `prune` | 按保留策略清理旧快照并 GC | 删除旧备份；先 usage/list 核对 |
| `rollback <id>` | 回滚插件与启用入口 | 先验证快照并建立当前状态备份；需手动重开 |
| `install <tgz>` | 安装指定校验包 | 会备份和写 profile；需核对包身份 |
| `migrate <tgz>` | 安装并迁移旧引用 | 同上，保留现有设置 |
| `apply` | 转发到原补丁 Apply | 写宿主、shim 和 override；需后续重开 |
| `revert` | 转发到补丁还原 | 保留 `prompt-inject.md`；需后续重开 |
| `uninstall` | 还原并卸载插件 | 删除插件相关内容；需后续重开 |
| `edit` | 编辑 `prompt-inject.md` | 可能创建默认文件并打开编辑器 |
| `legacy-status` | 原 `--status` 入口 | 原状态格式 |

## 原生模型工具

| 工具 | 用途 |
|---|---|
| `purge_status` | 当前宿主补丁、shim、override 与备份状态 |
| `purge_apply` | 应用当前版本全部补丁；返回写入摘要，重启后加载 |
| `purge_revert` | 还原当前宿主补丁，保留用户提示词文件 |

这些工具只覆盖对应基础动作。Community CLI 的扩展能力不要假装由原生工具完成。

## 聊天命令

### `/purge`

支持 `status`、`apply`、`revert`、`uninstall`、`edit`、`help`，常见别名包括 `s/a/r/e`。输出以当前命令注册结果为准；命令重名时可能使用备用注册名。

### `/rules`

| 命令 | 功能 |
|---|---|
| `/rules list` | 规则库、激活项、目标文件和同步状态 |
| `/rules use <id>` | 激活规则并写入指定 AGENTS.md/CLAUDE.md |
| `/rules create <id> [别名] [AGENTS.md|CLAUDE.md]` | 创建空规则，正文在面板编辑 |
| `/rules delete <id>` | 删除规则 |
| `/rules reset` | 清除激活状态并还原插件写入的目标；手改内容可能跳过 |
| `/rules help` | 帮助 |

### `/skills`

| 命令 | 功能 |
|---|---|
| `/skills list` | 列出 `$DSH_HOME/skills`、有效性和调用策略 |
| `/skills create <id> [说明]` | 创建 kebab-case Skill |
| `/skills import <路径>` | 从目录或 ZIP/TAR/TGZ 导入并校验 |
| `/skills delete <id>` | 删除对应技能目录；检查返回的备份路径 |
| `/skills help` | 帮助 |

Skill 的调用由 DSH 官方目录和加载器负责；写入“激活”文字不等于触发技能。

## 提示词与运行配置

### Profile 配置层

- `enabled`：总开关。
- `excludePresets`：按预设排除注入。
- `excludeSessions`：按精确会话 ID 排除三层注入。
- `layers.main`、`layers.boost`、`layers.protocol`：分别控制主注入、强化段、能力协议段。
- `autoApplyOnStart`、`autoUpdateOnStart`、`autoRevertOnMissing`：分别对应不同维护行为，不能混为一项。
- `autoRetry`、`retryMax`、`autoContinue`、`continueMax`、`continueText`：重试与续跑配置，当前面板/CLI 支持情况以实际版本为准。
- `injectOnce`、`stripMnemon`、`postPrompt`、`postPromptOrder`、`capabilityProtocol`、`hooksDenyBypass`：保持现有值，除非任务明确要求调整。

面板“提示词 → 注入与分层”通过宿主配置编辑服务写白名单字段。没有该服务时报告实际限制，不直接改 YAML 冒充同等结果。

### Tuning 层

`tuning.json` 可包含 `boost`、`injectPosition`、`askNoBlock`、`rewind`、`refusalRetry`、`refusalDecompose`、`refusalSeed`、`contextManagement`、`extraPatches`。其中 `permissionPatches` 在当前构建只是兼容字段；不要据此宣称权限补丁被开关。

默认关闭的 #18/#19 分别涉及重复调用提醒与工具结果修剪。当前版本可能将其折叠为 `contextManagement`；先用 `patches list` 和当前文档核对。

### 更新偏好

`autoCheck` 默认开、`autoInstall` 默认关，`intervalHours` 为 1–168 的整数。偏好位于 `$DSH_HOME/dsh-purge/update-preferences.json`；状态位于 `update-status.json`。面板可管理这些值。检查失败时 `hasUpdate` 可能为 `null`，不能写成“已经最新”。

## 简单意图路由

- “看看 Purge 状态” → `purge_status` 或 CLI `status`。
- “做完整自检” → CLI `selfcheck --text`；需要结构化证据用 `--json`。
- “确认模型收到注入” → `probe new`，随后新会话回显 nonce。
- “切换强化段/注入位置” → 对应 `boost` / `inject` 子命令。
- “清理备份” → 先 `usage` 和状态列表，再按明确任务 `prune`。
- “恢复上一版插件” → `rollback <id>`；与补丁 `revert` 分开。
- “卸载整个插件” → `uninstall`，并报告需手动重开。
