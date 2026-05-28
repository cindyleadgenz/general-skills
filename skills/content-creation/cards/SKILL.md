---
name: cards
version: 2.0.0
description: |
  社群图卡产生器 — 把任何文字内容转成品牌风格 IG 图卡，自动读取 DESIGN.md 套用品牌规范。支持三套品牌系统：cindy-ip / leadgenz / genzsis。触发时机：(1) 用户说「做图卡」「/cards」「帮我做 IG 图」「社群图卡」「把这篇做成图卡」, (2) 用户丢一段文字、文件路径、或文章网址要转成社群图。
user-invocable: true
last-updated: 2026-05-14
author: Cindy (adapted from Raymond Hou)
tags:
  - social-media
  - instagram
  - design
  - image-generation
---

# 社群图卡产生器

把任何文字内容转成品牌风格统一的 IG 图卡。
自动读取 DESIGN.md 套用对应品牌规范，无需每次手动指定颜色字体。

## 触发条件

- 「做图卡」
- 「/cards」
- 「帮我做 IG 图」
- 「社群图卡」
- 「把这篇做成图卡」
- `/cards --brand cindy-ip`（指定品牌）

## 品牌系统

三套品牌，对应 DESIGN.md 的三个设计系统：

| 参数 | 品牌 | 风格 |
|---|---|---|
| `--brand cindy-ip` | Cindy 个人 IP | 深色渐变底 + 粉色强调，电影感 |
| `--brand leadgenz` | LeadGenz Studio | 深蓝 + 粉色，专业 B2B |
| `--brand genzsis` | Genzsis Girl Talk | 奶油白 + 薰衣草紫，软糯甜酷 |

未指定时询问用户选择哪套品牌。

## DESIGN.md 位置

`/Users/shinglihcindytan/Downloads/cindy-agent/cindy-ai-agent/DESIGN.md`

## 模板位置

模板 HTML 文件在 skill 的 `assets/` 子文件夹：

- `assets/blue-dark/cover.html`
- `assets/blue-dark/content-text.html`
- `assets/blue-dark/content-image.html`
- `assets/blue-dark/cta.html`
- `assets/orange-light/cover.html`
- `assets/orange-light/content-text.html`
- `assets/orange-light/content-image.html`
- `assets/orange-light/cta.html`

注意：模板只是结构参考，颜色/字体/样式必须根据 DESIGN.md 对应品牌系统覆盖。

## 输出位置

`output/YYYY-MM-DD-{主题简称}/`（在当前工作目录下建立）

## 流程

### Step 0：读取 DESIGN.md（每次必做，第一步）

读取 `/Users/shinglihcindytan/Downloads/cindy-agent/cindy-ai-agent/DESIGN.md`，
确认本次使用哪套品牌设计系统（A/B/C），提取对应的：
- 背景色 / 渐变
- 主色 / 强调色 / 副色
- 字体规则（标题 / 正文 / 注释）
- 元件样式（子弹点格式、分隔线、takeaway 行等）
- handle

不读 DESIGN.md 直接做图 = 错误，必须先读。

### Step 1：收集内容

问用户内容来源：

> 你想做什么内容的图卡？
> 1. 贴一段文字给我
> 2. 给我一个网址（我会自动抓取内容）
> 3. 给我一个 Markdown 文件路径

如果是网址，用 Firecrawl 或 WebFetch 抓取。如果是文件路径，直接读取。

### Step 2：确认品牌

如果用户已指定 `--brand`，直接使用对应系统。
否则询问：
> 用哪套品牌？
> 1. Cindy IP（深色电影感）
> 2. LeadGenz（深蓝专业）
> 3. Genzsis（奶油甜酷）

### Step 3：选尺寸

> 1. 4:5（1080×1350）推荐
> 2. 1:1（1080×1080）

如果选 1:1，生成 HTML 时把 `.card` 的 height 改为 1080px。

### Step 4：拆解内容为卡片

1. 第 1 张一定是 cover
2. 中间是 content 卡，每张一个重点
3. 最后一张一定是 cta

**content-text vs content-image 判断：**
- 提到代码、UI、流程图 → 建议 content-image
- 用户主动提供图片 → content-image
- 其他 → content-text

**内容密度规则：**
- 标题最多 10 字
- 子弹点最多 4 个，每个不超过 20 字
- 宁可多拆，也不要塞太满

### Step 5：展示卡片规划，等用户确认

列出完整规划，标示哪张建议放图，等用户确认才往下。

### Step 6：生成预览 HTML 并开启浏览器

1. 读取模板 HTML 结构（从 `assets/{配色}/{版型}.html`）
2. **根据 DESIGN.md 对应品牌系统，覆盖 CSS 颜色、字体、元件样式**
3. Cindy IP 品牌具体规则：
   - 背景：`linear-gradient(160deg, #1a1a1a 0%, #2d2d2d 100%)`
   - 步骤标签：`#b3a0ff` 薰衣草紫小胶囊
   - 标题关键词：`#ff90d1` 粉色
   - 子弹点：`→` 箭头（粉色）+ 纯文字，无边框/无背景
   - 底部 takeaway 行：border-top 分隔线 + 白色加粗总结
   - handle：`@cindy大女主养成中`，底部居中
   - 字体：Noto Serif SC（宋体，非黑体/圆体）
4. 写成暂存 HTML 到 `output/YYYY-MM-DD-{主题}/`
5. 建立 preview.html 总览页（iframe scale 缩小），用浏览器打开

### Step 7：用户确认 & 修改循环

> 预览已经在浏览器打开了，看看有没有要调整的地方？确认 OK 就跟我说「汇出」。

可以来回修改多次，只改有变动的那张。

### Step 8：汇出 2x PNG

用户确认后才执行：

1. 确认 Playwright 已安装（没有就跑 `npx playwright install chromium`）
2. 用 `scripts/screenshot.mjs` 截图（deviceScaleFactor: 2）
3. 等 Google Fonts 加载（waitForTimeout 2500ms）
4. 删除 HTML 暂存档和 preview.html，只留 PNG

执行指令范例：
```bash
node {SKILL_DIR}/scripts/screenshot.mjs output/YYYY-MM-DD-{主题}/
```

### Step 9：完成

告知用户 PNG 位置。每次完成后，把新学到的用户偏好立即写回 DESIGN.md + memory/preferences.md。

## 注意事项

- **每次触发第一件事：读 DESIGN.md**，不读就不做
- 图片用绝对路径
- 页码格式 `N / 总数`（cover 和 cta 不放页码）
- 预览阶段不产出 PNG
- 汇出后不留 HTML 中间档
- Cindy IP 封面优先用 event 照片（`01 活动照片/` 下），无合适照片才用纯渐变底
- 产出完成后自动更新 DESIGN.md + memory/preferences.md
