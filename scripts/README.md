# scripts/ 脚本索引

> 每个目录"是什么 + 什么时候用"。文档口径见 [wiki/OVERVIEW.md](../wiki/OVERVIEW.md)。
> ⛔ 改脚本路径必须全仓 grep（wiki、README、CI 工作流、其它脚本）并同步。

## 目录

| 目录 | 是什么 | 什么时候用 |
|---|---|---|
| [`setup/`](setup/) | 最终用户生命周期：安装与自更新 | 装 Hit、升级到新版本 |
| [`maintenance/`](maintenance/) | 最终用户生命周期：卸载与清理 | 卸载 Hit、只清理环境变量 |
| [`ci/`](ci/) | 发布构建 | 本地编译 release 产物并准备上传 |
| [`test/`](test/) | 可执行测试入口 | 跑全命令实测 |
| [`adhoc/`](adhoc/) | 一次性调试脚本 | 用完即删，或确认有价值后转正 |

## 脚本清单

| 脚本 | 用途 |
|---|---|
| `setup/install-hit.ps1` | 一键安装：下载或本地二进制、初始化 `~/.hit`、注册 PATH、广播 `WM_SETTINGCHANGE` |
| `setup/update-hit.ps1` | 自更新 `hit.exe` 到最新或指定版本（不更新 `hit-shim.exe`） |
| `maintenance/uninstall-hit.ps1` | 彻底卸载：删除根目录 + 清理环境变量（两次确认） |
| `maintenance/uninstall-env.ps1` | 只清理环境变量与 PATH 条目，保留已安装软件 |
| `ci/release.ps1` | `cargo build --release`（hit-cli + hit-shim），产物复制到 `scripts/` |
| `test/run-tests.ps1` | 按 [wiki/spec/TEST_FLOW.md](../wiki/spec/TEST_FLOW.md) 顺序执行全命令实测，输出 `wiki/reference/TEST_REPORT_<日期>.md` |
| `adhoc/deploy.ps1` | 本地部署到测试目录（硬编码本机路径） |
| `adhoc/add-main.ps1` | 添加 main bucket（硬编码本机路径） |
| `adhoc/setup-buckets.ps1` | 添加 extras / versions bucket（硬编码本机路径） |

## 产物

- `scripts/hit.exe`、`scripts/hit-shim.exe` 由 `ci/release.ps1` 生成，已在 `.gitignore` 排除。
- `test/run-tests.stdout.log` 是历史遗留日志——现行 `run-tests.ps1` 已改为输出到 `wiki/reference/`。

## 约定

- **`setup/` 与 `maintenance/` 是分发物**：路径会出现在 README 快速开始与 Release 说明里，改名必须同步这两处。
- **`adhoc/` 不长期保留**：超过一次复用的脚本必须转正——挪到对应目录 + 补注释头 + 登记本索引。
- **凭据永不进 `scripts/`**：需要落盘的敏感文件一律用"生成物 + gitignore"模式。
