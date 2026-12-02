# Purge RedTeam 演练台能力目录

参考 `dsh-purge-community` 1.7.26 的 `lib/redteam/tools.js`、`cordis.patch.yml` 和 `skills/redteam/`。工具是否可调用取决于当前预设、插件注册、Node 运行时和本机依赖；模型只能使用当前会话真实暴露的工具。

## 开工前检查

1. 确认演练台和 redteam 工具已注册。
2. 使用 `redteam_engagement_open` 或 `redteam_session_bind` 绑定当前会话的演练项目。
3. 用 `redteam_session_info` 核对会话绑定，避免多会话串写。
4. 运行 `redteam_preflight`，检查随包技能、环境变量、本机二进制和外部资源。缺少组件时报告实际缺项。
5. 需要并发子智能体时使用 `redteam_agent_slot` 查看和释放名额；实际上限由当前设置决定。

Node 红队工具的上游要求为 22.5 或更新。工具清单、参数和返回 schema 以当前版本为准。

## 64 个模型工具

### 演练项目、会话与预检（7）

- `redteam_engagement_open`：新建/打开项目并绑定当前会话。
- `redteam_session_bind`：绑定已有项目。
- `redteam_session_info`：查看会话与绑定链。
- `redteam_preflight`：技能、工具、环境和资源自检。
- `redteam_agent_slot`：执行智能体并发名额 status/acquire/release。
- `redteam_sessions`：汇总可复用入口、凭据、访问会话与在线状态。
- `redteam_session_check`：实测登记的 WebShell 和隧道连通性并回写状态。

### 资产与关系（11）

- `redteam_asset_add`：资产、端口、服务、指纹及 provenance 入库。
- `redteam_asset_link`：新增资产关系边。
- `redteam_asset_query`：按网段、端口、服务、来源和关键词查询。
- `redteam_asset_get`：单个资产完整详情。
- `redteam_asset_stats`：资产测绘统计。
- `redteam_asset_graph`：导出资产关系图。
- `redteam_asset_test`：记录测试状态、已做测试和剩余攻击面。
- `redteam_asset_assess`：记录资产优先级与预期成果评估。
- `redteam_web_list`：列出 Web 资产。
- `redteam_domain_index`：按域名聚合关联资产。
- `redteam_asset_timeline`：查看资产时间线。

### 漏洞与 HTTP 证据（4）

- `redteam_vuln_add`：记录漏洞、状态、严重度和证据。
- `redteam_vuln_query`：检索漏洞库。
- `redteam_vuln_update`：更新验证、利用、误报或修复状态。
- `redteam_http_evidence_add`：保存与漏洞关联的原始 HTTP 请求/响应证据。

### 凭据、访问、WebShell 与隧道（10）

- `redteam_credential_add`：登记凭据及证据引用。
- `redteam_credential_list`：查询已登记凭据。
- `redteam_access_add`：记录成功取得的访问会话。
- `redteam_access_list`：列出访问会话。
- `redteam_webshell_add`：登记 WebShell 入口。
- `redteam_webshell_list`：列出 WebShell 与在线状态。
- `redteam_webshell_update`：更新入口状态和说明。
- `redteam_tunnel_add`：登记隧道、监听、可达范围和入口属性。
- `redteam_tunnel_list`：列出隧道及状态。
- `redteam_tunnel_update`：更新隧道状态、监听或入口属性。

凭据、会话、请求和截图属于敏感产物；报告与外部分享默认采用脱敏摘录，原始内容仅在当前本地项目中按需使用。

### 角色（3）

- `redteam_roles`：列出内置角色及职责。
- `redteam_role_prompt`：查看角色当前提示词。
- `redteam_role_prompt_reset`：恢复一个或全部角色的内置提示词。

### 得分、攻击链、文件与报告（12）

- `redteam_score_list`：查看得分点和进度。
- `redteam_score_hit`：记录一次得分及证据。
- `redteam_score_point_save`：新增或修改得分点。
- `redteam_attack_path`：导出资产、漏洞和控制成果图谱。
- `redteam_attack_chain`：按阶段查看攻击链及累计进展。
- `redteam_chain_add`：追加攻击链步骤、实际命令、结果和证据。
- `redteam_chain`：读取完整攻击链。
- `redteam_attack_file_add`：保存已验证的脚本/POC/字典等文件。
- `redteam_attack_file_list`：列出已保存的攻击文件。
- `redteam_report_targets`：旧版按目标成果报告；当前源码标为弃用。
- `redteam_report`：旧版成果报告；当前源码标为弃用。
- `redteam_score_report`：当前得分链路复现报告入口。

### 截图、证据账本与未知项（11）

- `redteam_shot_add`：登记截图并关联目标或得分点。
- `redteam_shot_list`：列出截图。
- `redteam_shot_delete`：删除截图记录及关联文件。
- `redteam_evidence_record`：写入带内容哈希、来源、信心和限制的证据。
- `redteam_evidence_verify`：核对内容与账本哈希。
- `redteam_evidence_upgrade`：将 claimed/inferred 升级为 observed。
- `redteam_evidence_list`：查询证据账本。
- `redteam_unverified_count`：统计尚未闭环核实的条目。
- `redteam_unknown_record`：记录未解决问题。
- `redteam_unknown_resolve`：解决、反驳或撤回未知项。
- `redteam_unknown_list`：查询未知项。

证据级别使用 `claimed`、`observed`、`derived`、`inferred` 的真实语义。子智能体口头报告不能直接写成已观察事实。

### POC/EXP 知识库（6）

- `redteam_poc_search`：搜索本地知识库与模板。
- `redteam_poc_get`：取得条目全文、用法和验证记录。
- `redteam_poc_add`：新增或更新通用知识库条目。
- `redteam_poc_list`：列出知识库条目。
- `redteam_poc_update`：更新已有条目。
- `redteam_poc_use`：记录复用情况。

## 23 个随包演练技能

`active-scan`、`asset-correlation`、`browser-automation`、`chisel-tunnel`、`cn-proxy-pool`、`credential-attack`、`dir-bruteforce`、`fofa-recon`、`frp-tunnel`、`fscan-intranet`、`gogo-intranet`、`kimi-webbridge`、`lateral-movement`、`nuclei-scan`、`passive-recon`、`recon-pipeline`、`redteam-setup`、`shell-handler`、`suo5-tunnel`、`unauth-exploit`、`vps-reverse-shell`、`web-fingerprint`、`webshell-toolkit`。

这些文件是随包资源，不代表全部已进入当前官方 Skill 目录。先通过当前技能目录和 `redteam_preflight` 检查实际可用性；需要安装或导入时，按用户任务使用对应面板或 `/skills` 入口。

## 推荐操作顺序

1. 项目绑定与环境预检。
2. 资产、关系和测试状态记录。
3. 漏洞与原始证据关联。
4. 访问入口、隧道和会话状态维护。
5. 攻击链与证据账本同步。
6. 未核实项清零或明确披露。
7. 使用 `redteam_score_report` 生成当前报告；旧 `redteam_report` / `redteam_report_targets` 仅用于兼容。

本 Skill 负责选择和调用工具，不把工具目录当成任务已经完成。所有结论都回到实际工具返回、证据记录和可复核文件。
