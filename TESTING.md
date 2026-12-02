# 测试说明

测试日期：2026-12-02  
发布状态：alpha  
结论：Skill 的加载、原生工具和只读 CLI 调用链通过；宿主完整运行状态仍有未确认项。

## 环境

- DSH 0.2.2-rc.5
- 当前安装的 Purge Community 1.7.25
- 能力参考源码 1.7.26

版本差异要求执行时以当前安装包的命令和工具 schema 为准。

## 已通过

- DSH `skill` 工具成功加载 `dsh-purge-community`。
- 原生 `purge_status` 成功返回真实状态。
- 静态覆盖：64 个 RedTeam 工具、23 个随包演练技能无缺失。
- 14 项只读 CLI 回归全部执行成功并返回有效 JSON：

| 测试 | 结果 |
|---|---|
| status | 退出码 0 |
| host-status | 退出码 0；state=unknown_runtime |
| diagnose | 退出码 0；checked=74、drifted=0、missing=0 |
| selfcheck --json | 退出码 0；state=unknown |
| audit --limit 3 | 退出码 0 |
| usage | 退出码 0 |
| inject | 退出码 0 |
| boost | 退出码 0 |
| retry | 退出码 0 |
| rewind | 退出码 0 |
| patches list | 退出码 0 |
| preset status | 退出码 0 |
| probe | 退出码 0 |
| reanchor list | 退出码 0 |

“执行通过”表示 Skill 能真实调用 CLI 并取得结构化结果，不表示宿主每层均已确认生效。

## 未确认项

- selfcheck：19 层 ok，1 层 unknown。未确认项为当前 profile 的权限选择，需要在运行中的面板重测。
- host-status：unknown_runtime。独立 CLI 没有取得当前服务的桌面入口证据，不能仅凭磁盘文件推断当前进程已加载。
- 测试 DSH 版本不在参考上游版本的明确验证清单内，兼容性级别为 unverified。

## 尚未执行的测试

- Apply、Revert、Rollback、Prune、Uninstall；
- 重锚写入、提示词保存、权限和更新设置修改；
- 面板独有功能的写入测试；
- RedTeam 实际任务；
- 重启后的运行时探针 A/B 验收。

公开包不包含测试机日志、备份、用户路径或 Claude 配置。

## 重复测试

`tests/read-only.ps1` 为纯 ASCII 脚本。通过环境变量传入当前实例路径，避免 Windows PowerShell 5.1 对非 ASCII 脚本路径的编码问题。

需要设置：

- `PURGE_TEST_CLI`
- `PURGE_TEST_OUTPUT`
- `PURGE_TEST_WORKSPACE`
- `DSH_HOME`
- `DSH_BASE`
- `PURGE_PROFILE_DIR`

结构验证可运行：

```sh
node tests/validate-structure.cjs
```
