# 钉钉周报直写工具

本项目通过钉钉官方 DingTalk Workspace CLI（`dws`）读取日志模板并创建周报，替代桌面端盲点、全选和剪贴板粘贴。项目位于 `G:\Wrok\提效工具目录\钉钉周报直写工具`。

## 当前状态

- 已锁定本地依赖 `dingtalk-workspace-cli@1.0.54`。
- 钉钉 OAuth 已授权，当前账号和 Token 均有效。
- 近期发件箱已确认实际模板为 `柒云阁美术周报`，正文主字段为 `本周工作内容`。
- 标准周报到旧日志同款色块 Markdown 的转换已生成正确结果。
- 默认提交命令是 `dry-run`，不会创建日志。
- 正式创建需要 `-Submit` 和固定确认短语同时存在。
- UTF-8 载荷、完整模板字段、DWS `dry-run` 和自动化测试均已通过。
- PowerShell 5.1 序列化卡死已修复：模板载荷改用纯 .NET 字典集合和 `JavaScriptSerializer`，避免 ETS 对象图循环引用。
- 2026-07-25 已使用当前会话四项项目更新完成首次真实周报提交，并通过 `entry get` 回查模板、字段和正文。

## 安全原则

- 正式创建日志前必须先输出预览，并获得用户对本次内容的明确确认。
- 不控制正在编辑的钉钉草稿，不发送 `Ctrl+A`，不覆盖已有正文。
- 不把 OAuth Token、企业凭据或用户身份信息写入仓库。
- `node_modules`、授权目录、临时请求和日志均为本地忽略内容。
- 首版只按钉钉日志模板字段写入，字体和底色由钉钉模板能力决定。

## 安装与检查

在项目目录执行：

```powershell
npm install
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-DingTalkConnection.ps1
```

首次登录推荐使用设备授权：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Start-DingTalkLogin.ps1 -Device
```

CLI 只会显示钉钉官方授权链接和设备码，不接收账号密码。授权凭据由 DWS 保存在用户配置目录，不写入本项目。

## 模板与预览

登录后列出日志模板：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-DingTalkReportTemplates.ps1
```

读取指定模板并保存到本地忽略的 `temp` 目录：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-DingTalkReportTemplate.ps1 -TemplateName "周报"
```

把 UTF-8 Markdown 转成日志字段载荷：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\New-DingTalkReportPayload.ps1 `
  -MarkdownPath "G:\Wrok\周报.md" `
  -FieldKey "<模板字段 key>"
```

默认只预览，不创建：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Submit-DingTalkReport.ps1 `
  -TemplateId "<模板 ID>" `
  -ContentsFile ".\temp\report-contents.json"
```

只有用户确认最终预览后，才允许正式创建：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\Submit-DingTalkReport.ps1 `
  -TemplateId "<模板 ID>" `
  -ContentsFile ".\temp\report-contents.json" `
  -Submit `
  -ConfirmText "CONFIRM_CREATE_DINGTALK_REPORT"
```

## 验证

```powershell
npm test
```

测试会验证 UTF-8 内容、JSON 载荷、DWS `dry-run`、色块转换和正式提交保护，不会创建钉钉日志。2026-07-25 完整测试已通过。

## 关键文件

- `scripts/Invoke-LocalDws.ps1`：只调用项目本地锁定的 DWS。
- `scripts/Start-DingTalkLogin.ps1`：启动 OAuth 或设备授权。
- `scripts/Get-DingTalkReportTemplates.ps1`：列出当前组织日志模板。
- `scripts/Get-DingTalkReportTemplate.ps1`：读取模板字段定义。
- `scripts/New-DingTalkReportPayload.ps1`：生成 UTF-8 日志字段 JSON。
- `scripts/Convert-WeeklyReportToDingTalkMarkdown.ps1`：生成旧日志同款黄色、绿色、蓝色、紫色色块 Markdown。
- `scripts/Initialize-DingTalkWeeklyReport.ps1`：从真实模板生成本地忽略配置。
- `scripts/New-DingTalkWeeklyReportContents.ps1`：使用纯 .NET DTO 组装完整模板字段，并支持可选诊断检查点。
- `scripts/Invoke-DingTalkWeeklyReport.ps1`：一键预览与受保护创建入口。
- `scripts/Submit-DingTalkReport.ps1`：默认预览、双条件确认后才正式创建。
- `tests/Test-PayloadAndDryRun.ps1`：无副作用的本地验证。
