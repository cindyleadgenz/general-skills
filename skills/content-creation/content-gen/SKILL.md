---
name: content-gen
version: 1.3.2
description: |
  LeadGenz 内容生产 SOP — 从 Content Calendar 触发，全自动完成脚本→贴文文案→字卡生图（中文＋英文）→Drive 上传→Calendar 更新的完整流程。触发时机：(1) 用户说「做content」「/content-gen」「出图」「出 carousel」「出 infographic」「做字卡」「写文案」，(2) Calendar 有 Approved + Need Review 的行待处理。前置自动化：每周二/四 9am MYT，远程 Agent 自动生成 idea 写入 Calendar 并发 email 提醒。
user-invocable: true
last-updated: 2026-05-21
author: Cindy
tags:
  - leadgenz
  - content
  - carousel
  - infographic
  - social-media
  - copywriting
---

# LeadGenz 内容自动化系统 — 完整流程 V4A

**账号：** LeadGenz（leadgenzstudio@gmail.com）
**生图方式：** HTML 字卡
**双语输出：** 每次必须同时产出中文版 + 英文版（脚本、文案、图片三样全部）

---

## 关键参数

| 项目 | 值 |
|---|---|
| Content Calendar | Spreadsheet ID: `1MkgaLw97vk-FPDc8eQW9IGs7RxnFf_8P_mllidmA_TY`，Sheet: `01 Content Idea` |
| Drive 父文件夹 | Storyline: `1cuv7qbYcksNXPNIQaaRzB_QqW0iRPo9-` |
| Brandkit 路径 | `/Users/shinglihcindytan/Downloads/cindy-agent/brandkit/` |
| Output 根目录 | `/Users/shinglihcindytan/Downloads/cindy-agent/brandkit/output/` |
| 业务背景文件 | `/Users/shinglihcindytan/Downloads/cindy-agent/CLAUDE.md` |
| rclone remote | `gdrive:` |

---

## 🤖 阶段零：自动 Idea 生产（定时，无需手动触发）

**本地 cron** — 每周二、四 9am MYT 自动运行
- 脚本：`/Users/shinglihcindytan/Downloads/cindy-agent/leadgenz-idea-gen.sh`
- crontab：`0 9 * * 2,4 /Users/shinglihcindytan/Downloads/cindy-agent/leadgenz-idea-gen.sh`
- 做什么：生成 1 个 idea → 写入 `pending-ideas.json` → 用 **Playwright 全自动发送** WhatsApp 通知给 601126882697（无需手动点发送）
- WhatsApp 消息格式：`新 Idea：[标题] [类型]\n回复 OK 表示同意，然后打开 Claude Code 输入 /content-gen 开始生产`

**你要做的：** 收到 WhatsApp 通知 → 回复 **OK** → 打开 Claude Code → 输入 `/content-gen`

---

## 🔵 阶段一：触发扫描

**步骤 1** — 读取 Content Calendar，找 **B列 = Approved & C列 = Need Review** 的行
- 若多行符合，询问用户先做哪一个
- 若 Calendar 无符合行，检查 `pending-ideas.json`：
  - 若有内容，取第一个 idea
  - **WhatsApp OK 验证（用 computer-use 控制 native WhatsApp App）：**
    1. 用 computer-use 打开 native WhatsApp app（`net.whatsapp.WhatsApp`）
    2. 搜索 "LeadGenz Studio" 或 "60 11-2688 2697" 找到对话
    3. 读取最新消息（只看最新一条回复），判断内容：
    4. **若是 "ok"（不分大小写）** → 视为 Approved，继续下一步
    5. **若是其他文字（修改指令）** → 视为修改要求，执行以下操作：
       - 根据回复内容修改 pending-ideas.json 的 title 或 type
       - 例如：「换个标题」→ 重新生成标题；「改成 infographic」→ 更新 type；「标题改成 XXX」→ 直接替换
       - 告知用户：「已根据你的指令修改：[新标题 / 新类型]，继续生产」
       - 以修改后的 idea 继续执行
    6. **若无新回复** → **停下**，告知用户：「还没收到你的 OK，请先在 WhatsApp 回复 OK 或修改指令再继续」
  - 确认 OK 后，用 Chrome MCP 写入 Calendar（E列=标题，F列=类型，C列=Need Review，B列=Approved）
  - 写入后清空 `pending-ideas.json`（改为 `[]`）
- 记录该行：行号、E列（标题）、F列（类型）

---

## 📝 阶段二：脚本 + 文案

**步骤 2** — 判断内容类型
- `infographic`（单图，1 张）
- `carousel`（多图，通常 5–9 张）

**步骤 3** — 调研参考内容
- 用 Firecrawl 搜索同类帖子
- 方法论：**一抄 二改 三超越**
- 提炼 3–5 个核心知识点
- **时效性检查**：确认这个话题在 2026 年仍然相关——提到的工具是当下主流（Claude、AI Agent、短视频算法等），用的例子和数据是近 1-2 年的，不使用已过时的平台功能或旧玩法。若话题本身已过时，告知用户并建议换题

**步骤 4** — 读取业务背景
- 读取 `CLAUDE.md`（Cindy 人设、LeadGenz 定位、目标受众）

**步骤 5** — 生成 Slide 脚本（**中英文各一份**）

**中文版脚本规范：**
- 语气：大女主，营销专业，接地气
- 每张 Slide 独立段落：主标题 + 副文案 + 设计备注
- 封面必须有主题句 + CTA 预告
- 结尾 Slide 必须有 CTA（「Comment SYSTEM」/「DM 我」/「Follow」等）

**英文版脚本规范：**
- 不是直译，要本地化（语感自然，面向 EN 受众）
- 同样每张 Slide 独立段落 + 设计备注
- 专有名词统一（LeadGenz, AI, content pipeline 等）

---

**步骤 6** — 生成贴文文案（**中英文各一份，另开 Doc 存放**）

文案结构：
```
【Hook】
第一句话 — 必须能 stop-scroll，3 秒内抓住注意力
（问句 / 数字开头 / 反常识 / 直戳痛点）

【正文】
3–5 段，每段 1–3 行
- 呼应 carousel 内容，但不要逐张复述
- 有逻辑递进：问题 → 原因 → 解法
- 中间插入 1 个 emoji 引导段落节奏

【CTA】
明确告诉读者下一步：
- 留言：「Comment「SYSTEM」我发你」/ 「Comment YES 你需要这个」
- 互动：「你中了几个？留言告诉我」
- Follow：「Follow 我，每周分享实战干货」

【Hashtags】
- IG：20–30 个，混合大众 + 垂直 + 品牌 tag
- XHS：5–10 个，以中文为主，带话题词
- FB：3–5 个，可省略
```

**输出格式（文案 Doc 结构）：**
```
## 中文文案
### IG 版
[hook + 正文 + CTA + hashtags]

### XHS 版
[hook + 正文 + CTA + hashtags，小红书语气更生活化]

### FB 版
[hook + 正文 + CTA + hashtags，3–5 个]

---

## English Caption
### LinkedIn Version
[hook + body + CTA + hashtags，专业语气，面向 B2B 受众]
```

> ⚠️ **CTA 一致性规则：** 文案 CTA 关键词必须与最后一张 Slide 上的 CTA 关键词完全一致。写文案前先 grep HTML 文件确认实际用词。

---

## 📁 阶段三：文件管理

**步骤 7** — 在 Storyline 父文件夹建主文件夹
- 先扫描现有文件夹最大序号（XX）
- 命名：`XX carousel - 标题` 或 `XX infographic - 标题`
- 工具：Drive MCP `create_file`（mimeType: `application/vnd.google-apps.folder`，parentId: `1cuv7qbYcksNXPNIQaaRzB_QqW0iRPo9-`）
- **记录返回的 folder ID**

**步骤 8** — 在步骤 7 的文件夹内建「English Version」子文件夹
- 命名：`English Version`
- 工具：Drive MCP `create_file`（parentId = 步骤 7 的 ID）
- **记录返回的 folder ID**

**步骤 9** — 建脚本 Doc（`XX 脚本 - 标题`）
- 放入步骤 7 的文件夹
- 写入中英文脚本，用标题分隔：
  ```
  ## 中文版
  [中文脚本，每张 Slide 一段]

  ## English Version
  [English script, one paragraph per slide]
  ```

**步骤 10** — 建文案 Doc（`XX 文案 - 标题`）
- 放入步骤 7 的文件夹（和脚本 Doc 同一层）
- 写入中文 IG/XHS 文案 + 英文 IG caption + 各平台 hashtags

---

## 🎨 阶段四：生图（HTML 字卡）

本阶段产出两套图，流程相同，分别执行。

### 中文版

**步骤 11** — 创建 Output 文件夹
- 路径：`/Users/shinglihcindytan/Downloads/cindy-agent/brandkit/output/XX-carousel-slug/`

**步骤 12** — 制作 `slides-zh.html`
- 复制 brandkit 模板（`/Users/shinglihcindytan/Downloads/cindy-agent/brandkit/index.html`）
- 按中文脚本逐张填入文案
- 保存为 `output/XX-carousel-slug/slides-zh.html`
- 用 Playwright 本地 HTTP server（端口 8787）预览确认排版

**步骤 13** — Playwright 截全图
```python
page.goto('http://localhost:8787/output/XX-carousel-slug/slides-zh.html')
page.screenshot(path='fullpage_zh.png', full_page=True)
```

> ⚠️ **懒渲染注意：** V4A brandkit 模板为纯 CSS 渐变，无外部图片，fullPage 截图正常。
> 若未来模板改为照片背景（CSS background-image: url(...)），必须改用逐 Slide 单独 HTML 截图方案（参见 V4B 步骤 13–14）。

**步骤 14** — Python 裁切 + resize
```python
from PIL import Image
img = Image.open('fullpage_zh.png')
# ⚠️ DPR=0.5：本机 Playwright CSS 1080×1350 → 物理像素 540×675，裁切用物理坐标
out_dir = '/Users/shinglihcindytan/Downloads/cindy-agent/brandkit/output/XX-carousel-slug/'
for i in range(N):  # N = Slide 总张数
    num = str(i+1).zfill(2)
    crop = img.crop((0, i*675, 540, (i+1)*675))
    slide = crop.resize((1080, 1350), Image.LANCZOS)
    slide.save(f'{out_dir}slide-zh-{num}.png', 'PNG')
```

### 英文版

**步骤 15** — 制作 `slides-en.html`
- 同上，但按英文脚本填文案
- 字体 body 部分：用 `DM Sans` 替代 `Noto Serif TC`
- 保存为同一 output 文件夹的 `slides-en.html`

**步骤 16** — Playwright 截全图 → `fullpage_en.png`

**步骤 17** — Python 裁切 + resize（同步骤 14 逻辑，输出改为 `slide-en-01.png` … `slide-en-XX.png`）

---

## ☁️ 阶段五：上传 & 收尾

**步骤 18** — 上传中文图到主文件夹
```bash
rclone copy /Users/shinglihcindytan/Downloads/cindy-agent/brandkit/output/XX-slug/ gdrive: \
  --drive-root-folder-id <步骤7的文件夹ID> \
  --include "slide-zh-*.png" \
  --progress
```

**步骤 19** — 上传英文图到 English Version 子文件夹
```bash
rclone copy /Users/shinglihcindytan/Downloads/cindy-agent/brandkit/output/XX-slug/ gdrive: \
  --drive-root-folder-id <步骤8的English Version文件夹ID> \
  --include "slide-en-*.png" \
  --progress
```

> ⚠️ **rclone 说明：**
> - remote 名称：`gdrive:`（本机已配置）
> - 自动跳过大小相同的文件；大小不同则覆盖
> - 以下方式已踩坑，禁止再试：Drive REST API（scope 不足 → 403）、Playwright file_upload（假上传）、Chrome MCP（domain 被屏蔽）

**步骤 20** — 验证上传
- 用 Drive MCP `search_files`（query: `parentId = '<folder_id>'`）确认两个文件夹的文件数量正确

**步骤 21** — 更新 Content Calendar

| 列 | 内容 |
|---|---|
| A | Date（格式：`Thu, 15/05/26`） |
| C | `Done` |
| D | Drive 主文件夹链接（步骤 7，中文图所在） |
| F | Posting Type |
| G | 内容系列（从下拉选，见下方颜色对照） |
| H | Style（参考上一行） |
| I | Platform（IG, XHS, FB） |

> 💡 **G列是彩色 Dropdown：** 若内容属于某个系列，直接从下拉选；若该系列还不在列表里，去 Data > Data Validation → 点 `G2:G100` 规则 → Add another item → 给新系列指定一个颜色 → Done

---

## ✅ 完成标准

每次执行完必须确认：
- [ ] **脚本 Doc**（`XX 脚本 - 标题`）有中英文 Slide 脚本
- [ ] **文案 Doc**（`XX 文案 - 标题`）有中文 IG/XHS 文案 + 英文 IG caption + 各平台 hashtags
- [ ] Drive 主文件夹有 `slide-zh-01` 到 `slide-zh-XX`（正确数量）
- [ ] Drive 「English Version」子文件夹有 `slide-en-01` 到 `slide-en-XX`（正确数量）
- [ ] Content Calendar 该行已更新（C列=Done，D列=Drive链接）

---

## Drive 文件夹结构（每次产出）

```
📁 XX carousel - 标题          ← 步骤7建立（主文件夹）
├── 📄 XX 脚本 - 标题           ← 步骤9（中英 Slide 脚本）
├── 📄 XX 文案 - 标题           ← 步骤10（中英贴文文案 + hashtags）
├── 🖼 slide-zh-01.png         ← 中文图（步骤18上传）
├── 🖼 slide-zh-02.png
├── ...
└── 📁 English Version         ← 步骤8建立
    ├── 🖼 slide-en-01.png     ← 英文图（步骤19上传）
    ├── 🖼 slide-en-02.png
    └── ...
```

---

## 关键规则

- 单图 = `infographic`，多图 = `carousel`，命名必须分清
- 序号 XX 延续 Storyline 文件夹现有最大编号（不可重复）
- 每次必须同时产出中文版 + 英文版，脚本、文案、图片三样缺一不可
- 文案 ≠ 脚本：脚本是 Slide 上的字，文案是发帖时的配文
- CTA 关键词：文案与最后一张 Slide 必须完全一致，写文案前先确认 HTML 里的实际用词
- Slide 总张数 N 由脚本决定（carousel 通常 5–9 张，infographic 1 张）
