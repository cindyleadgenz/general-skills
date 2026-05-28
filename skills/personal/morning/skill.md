# Morning Briefing

每天早上用一个命令，汇总今日行程 + 未读邮件。

## 触发条件

用户说以下任何一句话时触发：
- 「早安」
- 「morning briefing」
- 「今天有什么」
- 「morning」
- 「今天的安排」

## 步骤

### Step 1：检查 token

用 Bash 检查 `~/bin/gcp-token.json` 是否存在：
- 不存在 → 告知用户：「请先执行 `python3 ~/bin/google-auth.py` 完成 OAuth 授权（只需一次）」，停止
- 存在 → 继续

### Step 2：获取今天日期

```bash
date "+%Y-%m-%d %A"
```

### Step 3：并行获取日历和邮件

同时执行：
```bash
python3 ~/bin/calendar-today.py
python3 ~/bin/gmail-summary.py
```

### Step 4：汇总输出

把结果合并成如下格式：

```
🌅 早安！今天是 YYYY-MM-DD（星期X）

📅 今日行程
  • HH:MM  事件名称
  （没有行程时写：今天没有行程，专心做事！）

📬 未读邮件（过去24小时）
  • 主题  ← 寄件人
  （没有邮件时写：收件箱清空，状态良好 ✨）

✅ 今天加油！
```

### 错误处理

如果脚本报错（token 过期等），提示：
> Token 已过期，请重新执行 `python3 ~/bin/google-auth.py`
