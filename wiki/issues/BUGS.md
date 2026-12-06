# Bug 记录

> 星星数量表示严重程度，越多越严重。
> 已解决的 Bug 见 [SOLVED_BUGS.md](./SOLVED_BUGS.md)。

---

## `hit si` 变成直接安装第一个软件 ⭐⭐⭐⭐⭐ [已锁定]

> **锁定说明**：此功能需重新设计交互方案，暂不修复。锁定时间：2026-06-28。

---

## 已修复（第十二轮确认）✅

| Bug | 结果 |
|-----|------|
| 升级时 Junction 创建失败 os error 183 | ✅ `hit update --force` 成功升级 |
| `hit search/info` 指定 bucket 时返回未找到 | ✅ `hit search git --bucket main` 返回正确结果 |
| Bucket 更新时出现"无法打开 git 仓库"错误 | ✅ `hit bucket update` 正确处理无效 git 仓库 |
| `hit cleanup --cache` 输出为空 | ✅ 空缓存时输出"没有缓存文件需要清理" |
