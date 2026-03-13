require 'mail'
require 'time'

module Fastlane
  module Helper
    class PgyEmailNotifyHelper
      def send_email(params)
        configure_mail_delivery(params)
        mail = build_email(params)
        mail.deliver!
      end

      private

      def configure_mail_delivery(params)
        smtp_options = detect_smtp_options(params[:smtp_port])

        Mail.defaults do
          delivery_method :smtp, {
            address: params[:smtp_server],
            port: params[:smtp_port] || 25,
            domain: 'localhost.localdomain',
            user_name: params[:smtp_username],
            password: params[:smtp_password],
            authentication: :login,
            read_timeout: 30,
            **smtp_options
          }
        end
      end

      def detect_smtp_options(port)
        case port.to_i
        when 465
          # SSL 加密连接
          { ssl: true, enable_starttls_auto: false }
        when 587
          # STARTTLS 加密
          { enable_starttls_auto: true }
        else
          # 默认尝试 STARTTLS
          { enable_starttls_auto: true }
        end
      end

      def build_email(params)
        Mail.new do
          from    params[:from_address] || params[:smtp_username]
          to      parse_to_addresses(params[:to_addresses])
          subject render_subject(params)
          content_type 'text/html; charset=UTF-8'
          body    render_body(params)
        end
      end

      def parse_to_addresses(addresses)
        if addresses.is_a?(Array)
          addresses.join(', ')
        else
          addresses
        end
      end

      def render_subject(params)
        template = params[:subject] || "[构建通知] {app_name} {app_version} ({build_number}) 已发布"
        template.gsub('{app_name}', params[:app_name])
                 .gsub('{app_version}', params[:app_version])
                 .gsub('{build_number}', params[:build_number])
      end

      def render_body(params)
        timestamp = Time.now.strftime('%Y-%m-%d %H:%M:%S')
        platform = determine_platform(params)

        <<-HTML
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; }
    table { border-collapse: collapse; }
    td { padding: 8px 16px; border-bottom: 1px solid #eee; }
    td:first-child { font-weight: bold; background-color: #f5f5f5; }
    .btn { display: inline-block; padding: 12px 24px; background: #1890ff; color: white; text-decoration: none; border-radius: 4px; }
    .btn:hover { background: #096dd9; }
  </style>
</head>
<body>
  <h2>📦 新版本构建通知</h2>
  <table>
    <tr><td>应用名称</td><td>#{escape_html(params[:app_name])}</td></tr>
    <tr><td>版本号</td><td>#{escape_html(params[:app_version])}</td></tr>
    <tr><td>构建号</td><td>#{escape_html(params[:build_number])}</td></tr>
    <tr><td>平台</td><td>#{escape_html(platform)}</td></tr>
    <tr><td>发布时间</td><td>#{escape_html(timestamp)}</td></tr>
  </table>
  <p>
    <a href="#{params[:download_url]}" class="btn">点击下载安装</a>
  </p>
</body>
</html>
        HTML
      end

      def determine_platform(params)
        # 尝试从其他参数推断平台
        if params[:platform]
          params[:platform].to_s.capitalize
        else
          # 默认值
          "iOS/Android"
        end
      end

      def escape_html(text)
        text.to_s
          .gsub('&', '&amp;')
          .gsub('<', '&lt;')
          .gsub('>', '&gt;')
          .gsub('"', '&quot;')
          .gsub("'", '&#39;')
      end
    end
  end
end
