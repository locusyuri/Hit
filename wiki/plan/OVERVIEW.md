---
name: 规划总览
description: 阶段进度权威——Hit 现在做到哪、还剩哪些任务、有什么阻塞。开工前先读这里，再去 TODO.md 看逐项细节。
---

# 规划总览

> **进度权威**。本文件回答"现在做到哪"；逐项任务状态以 [TODO.md](./TODO.md) 为准。
> 灵感池见 [EUREKA.md](./EUREKA.md)，项目定位与功能特性见 [PROJECT.md](./PROJECT.md)。

---

## 📊 阶段进度

| Phase | 范围 | 进度 | 状态 |
|---|---|---|---|
| **Phase 1** | Scoop 基础能力（manifest / bucket / download / compress / win / shim / install / store / cli / 引导 / 测试框架） | 84 / 85 | 🟡 剩 1 项 |
| **Phase 2** | Scoop 高级功能（高级命令 / 依赖解析 / bucket 全局索引） | 20 / 20 | ✅ 完成 |
| **Phase 3** | Hit 增强功能（健康检查 / 镜像源 / 表格渲染 / 统一色彩） | 14 / 17 | 🟡 剩 3 项 |
| **Phase 4-5** | 远期展望 | — | ⬜ 未启动（见 [PROJECT.md](./PROJECT.md) 远期功能章节） |

**合计**：118 / 122 项已完成，4 项待办。

---

## 📋 未完成项

| 编号 | 任务 | 依赖 | 所属 |
|---|---|---|---|
| 1.10.8.5 | `bucket create` — 交互式创建 Bucket：初始化目录结构、生成 `bucket.json`、可选配合 `gh` CLI 推送至 GitHub | hit-core/bucket | Phase 1 |
| 3.2.1 | 配置多镜像源 | hit-common | Phase 3 |
| 3.2.2 | 实现速度测试 | hit-core/download | Phase 3 |
| 3.2.3 | 自动选择最快源 | 3.2.2 | Phase 3 |

> Phase 3 剩余工作全部集中在 **3.2 镜像源管理**；Phase 1 仅剩 `bucket create`。

---

## 🚧 阻塞与风险

活跃 Bug 见 [../issues/BUGS.md](../issues/BUGS.md)，当前 1 条 ⭐⭐⭐⭐⭐ 级：

| Bug | 状态 |
|---|---|
| `hit si` 变成直接安装第一个软件 | 已锁定（需重新设计交互方案，2026-06-28 锁定） |

已修复 Bug 留档见 [../issues/SOLVED_BUGS.md](../issues/SOLVED_BUGS.md)。

---

## 🛠️ 维护

- **完成任务** → 先更新 [TODO.md](./TODO.md) 对应行的状态，再同步本文件的阶段进度与未完成项清单。
- **完成一个 Phase** → 评审报告写入 `../issues/REVIEWS/REVIEW_X.Y.md`，结论回写 TODO.md / PROJECT.md。
- 本文件只写"结论级"进度，不复制 TODO 的任务描述——避免双写漂移。
