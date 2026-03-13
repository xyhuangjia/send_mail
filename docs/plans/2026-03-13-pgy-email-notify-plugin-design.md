# Fastlane PGY Email Notify 插件设计

## 概述

Fastlane 插件，用于在 App 上传到蒲公英(PGY) 后自动发送邮件通知。

## 功能特性

- 使用 SMTP 协议发送邮件
- 支持 iOS 和 Android 平台
- 支持默认收件人和动态参数覆盖
- 支持 SSL/TLS 端口自动适配
- 邮件内容包含：App 名称、版本号、构建号、下载链接

## 项目结构

```
fastlane-plugin-pgy_email_notify/
├── lib/
│   └── fastlane/
│       └── plugin/
│           └── pgy_email_notify/
│               ├── helper/
│               │   └── pgy_email_notify_helper.rb
│               └── actions/
│                   └── pgy_email_notify_action.rb
├── spec/
│   └── pgy_email_notify_action_spec.rb
├── fastlane-plugin-pgy_email_notify.gemspec
└── README.md
```

## Action 参数

| 参数 | 类型 | 必需 | 说明 |
|------|------|------|------|
| `smtp_server` | String | 是 | SMTP 服务器地址 |
| `smtp_port` | Integer | 否 | SMTP 端口，默认 25 |
| `smtp_username` | String | 是 | SMTP 用户名（邮箱地址） |
| `smtp_password` | String | 是 | SMTP 密码或授权码 |
| `from_address` | String | 否 | 发件人地址，默认同 smtp_username |
| `to_addresses` | String/Array | 是 | 收件人列表 |
| `subject` | String | 否 | 邮件标题，支持变量替换 |
| `app_name` | String | 是 | App 名称 |
| `app_version` | String | 是 | 版本号 |
| `build_number` | String | 是 | 构建号 |
| `download_url` | String | 是 | 蒲公英下载链接 |

## 邮件模板

### 邮件主题

```
[构建通知] {app_name} {app_version} ({build_number}) 已发布
```

### 邮件正文（HTML）

```html
<h2>📦 新版本构建通知</h2>
<table>
  <tr><td><b>应用名称</b></td><td>{app_name}</td></tr>
  <tr><td><b>版本号</b></td><td>{app_version}</td></tr>
  <tr><td><b>构建号</b></td><td>{build_number}</td></tr>
  <tr><td><b>平台</b></td><td>{platform}</td></tr>
  <tr><td><b>发布时间</b></td><td>{timestamp}</td></tr>
</table>
<p>
  <a href="{download_url}" style="padding: 10px 20px; background: #1890ff;
     color: white; text-decoration: none; border-radius: 4px;">
    点击下载安装
  </a>
</p>
```

## SSL/TLS 自动适配

| 端口 | 加密方式 |
|------|---------|
| 465 | SSL |
| 587 | STARTTLS |
| 其他 | 尝试 STARTTLS |

## 使用示例

```ruby
# Fastfile
default_platform(:ios)

platform :ios do
  desc "打包并上传到蒲公英，发送邮件通知"
  lane :beta do
    # 1. 构建应用
    gym(
      scheme: "MyApp",
      export_method: "ad-hoc"
    )

    # 2. 上传到蒲公英
    pgyer_upload = pgyer(
      api_key: "your_api_key",
      user_key: "your_user_key"
    )

    # 3. 发送邮件通知
    pgy_email_notify(
      smtp_server: "smtp.qq.com",
      smtp_port: 465,
      smtp_username: "bot@example.com",
      smtp_password: ENV["SMTP_PASSWORD"],
      app_name: "MyApp",
      app_version: pgyer_upload[:app_version],
      build_number: pgyer_upload[:app_build_version],
      download_url: pgyer_upload[:download_url]
    )
  end
end
```

## 常用 SMTP 配置

| 服务商 | 服务器地址 | 端口 | 加密方式 |
|--------|-----------|------|---------|
| QQ 邮箱 | smtp.qq.com | 465 | SSL |
| 163 邮箱 | smtp.163.com | 465 | SSL |
| Gmail | smtp.gmail.com | 587 | STARTTLS |

## 错误处理

- SMTP 连接失败 → 抛出明确错误信息
- 认证失败 → 提示检查用户名和密码
- 发送超时 → 30 秒超时限制
