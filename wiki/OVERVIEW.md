---
name: Hit wiki 总览
description: wiki 总入口——各目录定位、文档导航、单一权威源（SSOT）声明与维护约定。找不到文档该放哪、或不确定以哪份为准时先读这里。
---

# Hit wiki 总览

> **文档入口**。本文件说明各目录定位、文档导航、权威源归属与维护约定。

---

## 🗺️ 目录结构

```
wiki/
├── OVERVIEW.md           ← 你在这里：总入口
│
├── plan/                 # ① 规划 —— 接下来做什么、为什么这么做
│   ├── OVERVIEW.md       #   阶段进度权威：做到哪、还剩什么、有什么阻塞
│   ├── PROJECT.md        #   项目描述：定位、功能特性、目录结构、模块职责
│   ├── TODO.md           #   权威任务清单（Phase 1-3，逐项追踪）
│   └── EUREKA.md         #   灵感池：一句话点子，最宽松
│
├── issues/               # ② 日志 —— 做过什么、踩过什么坑
│   ├── BUGS.md           #   活跃 Bug（未解决）
│   ├── SOLVED_BUGS.md    #   已修复 Bug 留档
│   └── REVIEWS/          #   阶段评审报告 REVIEW_X.Y.md
│
├── spec/                 # ③ 规范 —— 必须遵守的约定
│   ├── TECH_STACK.md     #   依赖清单与选型理由
│   ├── DEV_FLOW.md       #   初始化、构建、测试、发布命令
│   ├── TEST_FLOW.md      #   实测流程（脚本 run-tests.ps1 依此执行）
│   ├── MANIFEST_FORMAT.md    # Scoop 兼容格式 + Hit 扩展字段
│   └── REFERENCE_PROJECTS.md # ref/ 下参考项目的用途
│
├── design/               # ④ 说明 —— 为什么是这样（⏳ 待建，见下）
│
└── reference/            # 原始输入（只读）
    ├── TEST_REPORT_2026-07-11.md  # 实测原始输出留档
    ├── forum-post.md              # 参赛论坛帖
    └── forum-post.origin.md       # 论坛帖原始模板
```

### 各目录放什么 / 不放什么

| 目录 | 放 | 不放 |
|---|---|---|
| `plan/` | 目标、任务分解、进度、灵感、决策 | 已完成事项的追忆（那是 `issues/`）；格式契约（那是 `spec/`） |
| `issues/` | Bug、评审记录 | 进行中的设计方案（那是 `plan/`） |
| `spec/` | 技术栈、命令、格式契约、必须遵守的约定 | 设计动机（那是 `design/`） |
| `design/` | 需求结论、架构与数据流、机制说明 | 步骤式操作说明（那是 `spec/`） |
| `reference/` | 外部一手材料、原始输出 | 任何需要维护的内容 |

### ⏳ `design/` 待建

`design/` 目前为空——git 不保留空目录，故未创建。**当出现"为什么是这样"类内容时再建**，首批候选：
`REQUIREMENTS.md`（需求结论）、`ARCHITECTURE.md`（shim / persist / bucket 数据流）。

在 `design/` 建成前，需求与架构说明暂由 [plan/PROJECT.md](plan/PROJECT.md) 承载。

---

## 📋 文档导航

| 文档 | 定位 | 什么时候读 |
|---|---|---|
| [plan/OVERVIEW.md](plan/OVERVIEW.md) | 阶段进度、未完成项、阻塞 | 想知道"现在做到哪" |
| [plan/PROJECT.md](plan/PROJECT.md) | 项目定位、功能特性、目录结构、模块职责 | 新加入、架构审查 |
| [plan/TODO.md](plan/TODO.md) | **Phase 1-3 权威任务清单** | 日常开发、进度追踪 |
| [plan/EUREKA.md](plan/EUREKA.md) | 灵感池 | 有新点子时 |
| [issues/BUGS.md](issues/BUGS.md) | 活跃 Bug | 排查问题、回归验证 |
| [issues/SOLVED_BUGS.md](issues/SOLVED_BUGS.md) | 已修复 Bug 留档（含根因） | 遇到相似现象时查根因 |
| `issues/REVIEWS/REVIEW_*.md` | 阶段代码评审报告 | 复核某阶段的审查结论 |
| [spec/TECH_STACK.md](spec/TECH_STACK.md) | 依赖清单、选型理由、备选对比 | 加依赖、做技术选型 |
| [spec/DEV_FLOW.md](spec/DEV_FLOW.md) | 初始化、构建、测试、发布命令 | 搭环境、发版 |
| [spec/TEST_FLOW.md](spec/TEST_FLOW.md) | 全命令实测流程与预期结果 | 跑实测、写测试报告 |
| [spec/MANIFEST_FORMAT.md](spec/MANIFEST_FORMAT.md) | Scoop 兼容 JSON 格式 + Hit 扩展字段 | 改 manifest 解析 |
| [spec/REFERENCE_PROJECTS.md](spec/REFERENCE_PROJECTS.md) | `ref/` 下 Scoop / Hok / Main 的用途 | 查参考实现 |
| `reference/*` | 原始输入，只读 | 需要一手材料时 |

---

## 🎯 单一权威源（SSOT）

**每个事实类型只有一个权威载体；其他文档只引用、不复制。** 复制导致的双写漂移是 wiki 腐烂的头号原因。

| 事实类型 | 权威载体 |
|---|---|
| 阶段进度 / 阻塞 | [plan/OVERVIEW.md](plan/OVERVIEW.md) |
| 任务清单与逐项状态 | [plan/TODO.md](plan/TODO.md) |
| 项目定位与功能特性 | [plan/PROJECT.md](plan/PROJECT.md) |
| 代码结构与模块职责 | [plan/PROJECT.md](plan/PROJECT.md)（暂；待抽离至 `spec/STRUCTURE.md`） |
| 技术栈 | [spec/TECH_STACK.md](spec/TECH_STACK.md) |
| 构建 / 测试 / 发布命令 | [spec/DEV_FLOW.md](spec/DEV_FLOW.md) |
| 实测流程 | [spec/TEST_FLOW.md](spec/TEST_FLOW.md) |
| Manifest 格式契约 | [spec/MANIFEST_FORMAT.md](spec/MANIFEST_FORMAT.md) |
| 活跃 Bug | [issues/BUGS.md](issues/BUGS.md) |
| 已修复 Bug 历史 | [issues/SOLVED_BUGS.md](issues/SOLVED_BUGS.md) |
| 阶段评审结论 | `issues/REVIEWS/REVIEW_*.md` |
| 需求结论 | ⏳ 待建 `design/REQUIREMENTS.md` |

### 冲突裁决

- **Phase 1-3 范围内，`plan/TODO.md` 是唯一权威**——其他文档与它冲突时，以它为准。
- 冲突发生时：改权威载体并同步所有引用；无法当场定夺的，在本文件登记裁决。

---

## 🔄 文档流转

```
新想法 → EUREKA.md（灵感池，一句话）
            │ 确定要实施
            ▼
         PROJECT.md（补充功能描述）
            │ 进入开发
            ▼
         TODO.md（拆解任务、追踪状态）
            │ 完成一阶段
            ▼
         issues/REVIEWS/REVIEW_X.Y.md（评审）
            │ 结论回写
            ▼
         TODO.md / PROJECT.md
```

1. **新想法诞生** → 写入 `EUREKA.md`，一句话核心思路
2. **确定要实施** → 在 `PROJECT.md` 补充功能描述
3. **进入开发** → 在 `TODO.md` 拆解任务并标注状态
4. **完成审查** → 报告写入 `issues/REVIEWS/`，决策意见回退到 `TODO.md` 或 `PROJECT.md`

**评审报告两栏分离**：`📋 用户意见`（项目所有者决策，**必须遵从**）vs 审查问题（可修可留）。

---

## 🧭 新文档归属判据

拿不准放哪时问三问：

1. 它描述**现在/未来**还是**过去**？→ 未来 `plan/`；过去 `issues/`
2. 它是**必须遵守**还是**帮助理解**？→ 遵守 `spec/`；理解 `design/`
3. 它是**别人的东西**还是**我们的结论**？→ 别人的 `reference/`；我们的其余四目录

---

## 🛠️ 维护约定

1. **改任务 / 进度** → 同步 `plan/TODO.md`（逐项状态）与 `plan/OVERVIEW.md`（阶段进度）。
2. **改技术栈** → 同步 `spec/TECH_STACK.md`。
3. **改构建 / 测试命令** → 同步 `spec/DEV_FLOW.md` 与 `spec/TEST_FLOW.md`（`scripts/test/run-tests.ps1` 依赖后者）。
4. **改 manifest 解析** → 同步 `spec/MANIFEST_FORMAT.md`。
5. **完成一个阶段** → 评审报告写入 `issues/REVIEWS/REVIEW_X.Y.md`，结论回写 `TODO.md` / `PROJECT.md`。
6. **重命名或删除文档 → 全仓 grep 旧文件名，把引用一并改掉**（`docs/` → `wiki/` 迁移涉及 8 个外部文件：AGENTS.md、README.md、`.agents/commands/run-phase.md`、4 个 skill、`scripts/test/run-tests.ps1`）。
7. **作废文档** → 原地留档 + `status: outdated` 横幅，不删除（历史可追溯）。
8. **凭据永不进 wiki** —— 密钥、口令走密钥管理，文档只写"在哪取"，不写值。

### 文件命名

- `PREFIX.NAME.md`：语义名用 kebab-case 英文；文件名首字母大写，目录名一律小写。
- 常用前缀：`GUIDE.`（任务指导书）、`REVIEW_`（阶段评审）、`OVERVIEW`（总览/索引）、`TEMPLATE`（格式模板）。
- `reference/` 允许保留中文原名——它是原文，不该被重命名。
- **一个文件一个主题**。

### 文档 YAML 头

每个**新建**文档正文前必须有 YAML 头（`name` + `description`），让读者与 Agent 不打开正文即可判断文档功能：

```markdown
---
name: <语义名>
description: <一句话：解决什么问题 + 什么时候读>
---
```

可选字段：`status`（`active` / `outdated` / `deprecated`）、`version`（`vN`）、`tags`。
⛔ 不设 `updated`——时间线交给 git。
