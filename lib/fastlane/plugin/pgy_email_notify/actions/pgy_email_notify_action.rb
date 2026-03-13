require 'fastlane/action'
require_relative '../helper/pgy_email_notify_helper'

module Fastlane
  module Actions
    class PgyEmailNotifyAction < Action
      def self.run(params)
        UI.message("开始发送邮件通知...")

        helper = Fastlane::Helper::PgyEmailNotifyHelper.new
        helper.send_email(params)

        UI.success("邮件发送成功！")
      end

      def self.description
        "在 App 上传到蒲公英后发送邮件通知"
      end

      def self.details
        "使用 SMTP 协议发送邮件，支持 iOS 和 Android 平台"
      end

      def self.available_options
        [
          FastlaneCore::ConfigItem.new(key: :smtp_server,
                                       description: "SMTP 服务器地址",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :smtp_port,
                                       description: "SMTP 端口 (465=SSL, 587=STARTTLS, 默认25)",
                                       optional: true,
                                       default_value: 25,
                                       type: Integer),
          FastlaneCore::ConfigItem.new(key: :smtp_username,
                                       description: "SMTP 用户名 (邮箱地址)",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :smtp_password,
                                       description: "SMTP 密码或授权码",
                                       optional: false,
                                       type: String,
                                       sensitive: true),
          FastlaneCore::ConfigItem.new(key: :from_address,
                                       description: "发件人地址 (默认同 smtp_username)",
                                       optional: true,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :to_addresses,
                                       description: "收件人列表 (数组或逗号分隔字符串)",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :subject,
                                       description: "邮件标题，支持变量: {app_name}, {app_version}, {build_number}",
                                       optional: true,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :app_name,
                                       description: "App 名称",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :app_version,
                                       description: "版本号",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :build_number,
                                       description: "构建号",
                                       optional: false,
                                       type: String),
          FastlaneCore::ConfigItem.new(key: :download_url,
                                       description: "蒲公英下载链接",
                                       optional: false,
                                       type: String)
        ]
      end

      def self.authors
        ["Your Name"]
      end

      def self.is_supported?(platform)
        true
      end
    end
  end
end
