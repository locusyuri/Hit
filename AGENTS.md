# Hit

用 Rust 编写的 Windows 包管理器，完全兼容 Scoop 的 bucket/manifest 生态。首要约束是 **Scoop 兼容性**——manifest JSON 格式、bucket 目录布局、shim/persist 机制必须与现有 Scoop bucket 兼容。规范性内容一律以 wiki 为准，本文件只保留极简约定。

## 先查文档

总入口 `@wiki/OVERVIEW.md`（目录定位 + 单一权威源 + 维护约定），按需加载，不要一次性全读。最高频的四份：

- `@wiki/plan/OVERVIEW.md` — 做到哪、还剩什么
- `@wiki/plan/TODO.md` — 任务清单与逐项状态（Phase 1-3 权威，冲突时以它为准）
- `@wiki/spec/MANIFEST_FORMAT.md` — manifest 格式与 Hit 扩展字段（兼容性实现必读）
- `@wiki/spec/DEV_FLOW.md` — 构建、测试、发布命令

行为基准在 `ref/`：`ref/Scoop/`（原版 PowerShell）、`ref/Hok/`（Rust 架构参考）、`ref/Main/`（manifest 兼容性测试）。

## 核心原则

- **不臆断**：假设显式说明；不确定就问，多种解读先提出再选。
- **简洁至上**：最少代码解决问题，不加未要求的功能、抽象层、配置项。
- **精准改动**：只改必须改的，不顺手重构或格式化无关代码；只清理自己改动造成的孤立代码。
- **目标导向**：先转成可验证标准（修 bug 先复现，重构先跑通测试），多步任务先列步骤与验证点。

## 项目特有

- **工作区**：Cargo workspace，crate 位于 `crates/`，新建遵循 `hit-<name>`。
- **Rust**：edition 2024（注意与 2021 的差异）；改 `.rs` 后自动跑 `cargo check`；`Cargo.lock` 用 `cargo update` 更新，不手改。
- **Windows**：UAC 提升、注册表、PATH、`WM_SETTINGCHANGE` 广播走 `windows` / `winreg` crate。
- **PowerShell**：一律用 `pwsh`（7），不要用 `powershell`（5）。
- **注释**：中文；写函数用途、复杂逻辑、关键变量、改动原因，过于简单的逻辑不写。
- **分支**：直接在 `main` 开发，不用 feature 分支。

## 自动提交

完成一件事就提交，不用等确认。

- 中文 Conventional Commits：`type(scope): 说明`，正文用 `-` 列要点。
- 只 `git add` 本次改动涉及的文件，不用 `git add .`；一次逻辑改动一个提交。
- 只提交到本地，不自动 push。
- 多行信息用 `git commit -F 临时文件`（UTF-8 无 BOM），提交完删掉。
