//! `hit si` — 交互式搜索安装
//!
//! 使用 dialoguer 提供 fzf 风格的交互式选择：
//! 1. 搜索所有 bucket 中匹配的软件包
//! 2. 展示列表供用户选择（↑↓ 选择，Enter 确认，Esc 取消）
//! 3. 同名多 bucket 时二次选择来源
//! 4. 执行安装

use std::sync::atomic::AtomicBool;

use clap::Args as ClapArgs;
use hit_common::Session;
use hit_core::bucket::index::build_index;
use hit_core::manifest::{parse_str, Arch};
use owo_colors::OwoColorize;

/// 交互式搜索安装参数
#[derive(ClapArgs, Debug)]
pub struct Args {
    /// 搜索关键词
    pub query: String,

    /// 限定搜索的 Bucket 名称
    #[arg(short, long)]
    pub bucket: Option<String>,

    /// 同时搜索描述（默认仅匹配名称，避免 digital→git 等误匹配）
    #[arg(short, long)]
    pub desc: bool,

    /// 强制重装（即使已安装）
    #[arg(short, long)]
    pub force: bool,
}

/// 截断字符串到指定长度
fn truncate(s: &str, max_len: usize) -> String {
    if s.len() <= max_len {
        s.to_string()
    } else {
        s.chars().take(max_len - 1).collect::<String>() + "…"
    }
}

/// 执行交互式搜索安装
pub fn execute(args: &Args, session: &Session) -> anyhow::Result<()> {
    // 1. 构建索引
    let index = build_index(session)?;

    // 2. 搜索匹配结果
    let mut results = index.search(&args.query, args.desc);

    // 过滤 bucket
    if let Some(ref bucket_name) = args.bucket {
        results.retain(|p| p.bucket == *bucket_name);
    }

    if results.is_empty() {
        println!("未找到匹配 '{}' 的软件", args.query);
        return Ok(());
    }

    // 3. 计算各列最大宽度，实现对齐
    let max_name = results.iter().map(|p| p.name.len()).max().unwrap_or(0);
    let max_version = results.iter().map(|p| p.version.len()).max().unwrap_or(0);
    let max_bucket = results.iter().map(|p| p.bucket.len()).max().unwrap_or(0);

    // 构建对齐的选择列表
    let items: Vec<String> = results
        .iter()
        .map(|p| {
            format!(
                "{:<name_width$}  {:<version_width$}  [{:<bucket_width$}]  {}",
                p.name,
                p.version,
                p.bucket,
                truncate(&p.description, 40),
                name_width = max_name,
                version_width = max_version,
                bucket_width = max_bucket
            )
        })
        .collect();

    // 4. dialoguer 交互选择（带高亮样式）
    let theme = dialoguer::theme::ColorfulTheme::default();
    let selection = dialoguer::Select::with_theme(&theme)
        .with_prompt("选择要安装的软件（↑↓ 选择，Enter 确认，Esc 取消）")
        .items(&items)
        .default(0)
        .interact_opt()?;

    let index_selected = match selection {
        Some(i) => i,
        None => {
            println!("已取消");
            return Ok(());
        }
    };

    let chosen = results[index_selected];
    let app_name = &chosen.name;

    // 5. 同名多 bucket 处理：二次选择来源
    let candidates = index.find(app_name);
    let bucket = if candidates.len() == 1 {
        candidates[0].bucket.clone()
    } else if candidates.len() > 1 {
        let bucket_items: Vec<String> = candidates
            .iter()
            .map(|p| format!("{} ({})", p.bucket, p.version))
            .collect();

        let bucket_selection = dialoguer::Select::with_theme(&theme)
            .with_prompt("选择安装来源")
            .items(&bucket_items)
            .default(0)
            .interact_opt()?;

        match bucket_selection {
            Some(i) => candidates[i].bucket.clone(),
            None => {
                println!("已取消");
                return Ok(());
            }
        }
    } else {
        return Err(anyhow::anyhow!("未找到软件 '{}'", app_name));
    };

    // 6. 读取 manifest
    let manifest_path =
        hit_core::bucket::manifest_path(session.buckets_path(), &bucket, app_name);

    let content = std::fs::read_to_string(&manifest_path).map_err(|e| {
        anyhow::anyhow!(
            "读取 manifest 失败 ({}): {e}",
            manifest_path.display()
        )
    })?;

    let manifest = parse_str(&content).map_err(|e| {
        anyhow::anyhow!(
            "解析 manifest '{}' 失败: {e}",
            manifest_path.display()
        )
    })?;

    // 7. 已安装检测
    let db = hit_core::store::Db::load(&hit_core::store::db_path(session)).ok();
    let db_installed = db
        .as_ref()
        .map(|d| d.is_installed(app_name))
        .unwrap_or(false);

    if db_installed && !args.force {
        return Err(anyhow::anyhow!(
            "'{}' 已安装，如需重装请使用 --force",
            app_name
        ));
    }

    // 目录残留清理
    let app_dir = session.apps_path().join(app_name);
    if app_dir.exists() && !db_installed {
        std::fs::remove_dir_all(&app_dir).ok();
    }

    // 8. 执行安装
    println!("{} {} ...", "安装".cyan().bold(), app_name);

    let arch = Arch::current();
    let options = hit_core::install::InstallOptions {
        force: args.force,
        arch,
        no_deps: false,
        global: false,
        should_interrupt: AtomicBool::new(false),
    };

    let result = hit_core::install::install(session, app_name, &manifest, &bucket, &options)?;

    println!(
        "{} {} {} 安装完成（{}）",
        "✔".green().bold(),
        app_name.bold(),
        result.version.green(),
        result.shims_created.len().to_string().green()
    );

    Ok(())
}
