# fastlane-plugin-pgy_email_notify

[![fastlane Plugin](https://img.shields.io/badge/fastlane--plugin-compatible-brightgreen.svg)](https://github.com/fastlane/fastlane)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

在 App 上传到蒲公英(PGY) 后自动发送邮件通知的 Fastlane 插件。

## 功能特性

- 使用 SMTP 协议发送邮件
- 支持 iOS 和 Android 平台
- 支持默认收件人和动态参数覆盖
- 支持 SSL/TLS 端口自动适配
- 美观的 HTML 邮件模板

## 安装

```bash
fastlane add_plugin pgy_email_notify
```

或手动安装：

```bash
cd fastlane
gem install 'fastlane-plugin-pgy_email_notify'
```

## 使用方法

### 基础用法

```ruby
pgy_email_notify(
  smtp_server: "smtp.qq.com",
  smtp_port: 465,
  smtp_username: "your_email@qq.com",
  smtp_password: "your_smtp_password_or_auth_code",
  to_addresses: "team@example.com,tester@example.com",
  app_name: "MyApp",
  app_version: "1.0.0",
  build_number: "100",
  download_url: "https://www.pgyer.com/xxxxx"
)
```

### 与 pgyer 插件配合使用

```ruby
lane :beta do
  # 1. 构建应用
  gym(
    scheme: "MyApp",
    export_method: "ad-hoc"
  )

  # 2. 上传到蒲公英
  pgyer_result = pgyer(
    api_key: ENV["PGYER_API_KEY"],
    user_key: ENV["PGYER_USER_KEY"]
  )

  # 3. 发送邮件通知
  pgy_email_notify(
    smtp_server: "smtp.qq.com",
    smtp_port: 465,
    smtp_username: "bot@example.com",
    smtp_password: ENV["SMTP_PASSWORD"],
    app_name: "MyApp",
    app_version: pgyer_result[:app_version],
    build_number: pgyer_result[:app_build_version],
    download_url: pgyer_result[:download_url]
  )
end
```

### 自定义邮件主题

```ruby
pgy_email_notify(
  # ... 其他参数
  subject: "🎉 {app_name} v{app_version} 准备好测试啦！"
)
```

## 参数说明

| 参数 | 类型 | 必需 | 说明 |
|------|------|------|------|
| `smtp_server` | String | ✅ | SMTP 服务器地址 |
| `smtp_port` | Integer | ❌ | SMTP 端口，默认 25 |
| `smtp_username` | String | ✅ | SMTP 用户名（邮箱地址） |
| `smtp_password` | String | ✅ | SMTP 密码或授权码 |
| `from_address` | String | ❌ | 发件人地址，默认同 smtp_username |
| `to_addresses` | String/Array | ✅ | 收件人列表 |
| `subject` | String | ❌ | 邮件标题 |
| `app_name` | String | ✅ | App 名称 |
| `app_version` | String | ✅ | 版本号 |
| `build_number` | String | ✅ | 构建号 |
| `download_url` | String | ✅ | 蒲公英下载链接 |

## 常用 SMTP 配置

| 服务商 | 服务器地址 | 端口 | 获取密码/授权码 |
|--------|-----------|------|----------------|
| QQ 邮箱 | smtp.qq.com | 465 | 设置 -> 账户 -> POP3/SMTP |
| 163 邮箱 | smtp.163.com | 465 | 设置 -> POP3/SMTP/IMAP |
| Gmail | smtp.gmail.com | 587 | Google 账户安全设置 |
| 企业邮箱 | 咨询管理员 | 465/587 | 咨询管理员 |

**提示**：建议使用环境变量存储敏感信息：

```ruby
# .env 文件
SMTP_PASSWORD=your_password_here
PGYER_API_KEY=your_pgyer_api_key

# Fastfile
smtp_password: ENV["SMTP_PASSWORD"]
```

## 邮件模板预览

发送的邮件样式如下：

> 📦 新版本构建通知
>
> | | |
> |---|---|
> | 应用名称 | MyApp |
> | 版本号 | 1.0.0 |
> | 构建号 | 100 |
> | 平台 | iOS |
> | 发布时间 | 2026-03-13 09:30:00 |
>
> [点击下载安装]

## 端口与加密方式

| 端口 | 加密方式 |
|------|---------|
| 465 | SSL |
| 587 | STARTTLS |
| 25 | 尝试 STARTTLS |

插件会根据端口自动选择合适的加密方式。

## 错误排查

1. **认证失败**：检查用户名和密码/授权码是否正确
2. **连接超时**：检查网络连接和防火墙设置
3. **端口错误**：确认 SMTP 服务器使用的正确端口

## 开发

```bash
# 运行测试
bundle exec rspec

# 本地测试插件
cd fastlane-plugin-pgy_email_notify
gem build *.gemspec
gem install *.gem
```

## 许可证

MIT License
