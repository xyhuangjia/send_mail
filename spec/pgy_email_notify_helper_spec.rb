require 'spec_helper'

describe Fastlane::Helper::PgyEmailNotifyHelper do
  let(:helper) { Fastlane::Helper::PgyEmailNotifyHelper.new }
  let(:base_params) do
    {
      smtp_server: 'smtp.example.com',
      smtp_port: 587,
      smtp_username: 'test@example.com',
      smtp_password: 'password123',
      from_address: 'sender@example.com',
      to_addresses: 'recipient@example.com',
      subject: '[构建通知] {app_name} {app_version} 已发布',
      app_name: 'TestApp',
      app_version: '1.0.0',
      build_number: '100',
      download_url: 'https://www.pgyer.com/abc123',
      platform: 'ios'
    }
  end

  describe '#parse_to_addresses' do
    it 'returns string as-is when input is a string' do
      result = helper.send(:parse_to_addresses, 'user1@example.com')
      expect(result).to eq('user1@example.com')
    end

    it 'joins array addresses with comma' do
      result = helper.send(:parse_to_addresses, ['user1@example.com', 'user2@example.com'])
      expect(result).to eq('user1@example.com, user2@example.com')
    end

    it 'handles single element array' do
      result = helper.send(:parse_to_addresses, ['user1@example.com'])
      expect(result).to eq('user1@example.com')
    end

    it 'handles multiple comma-separated addresses' do
      result = helper.send(:parse_to_addresses, 'user1@example.com,user2@example.com,user3@example.com')
      expect(result).to eq('user1@example.com,user2@example.com,user3@example.com')
    end
  end

  describe '#detect_smtp_options' do
    it 'returns SSL options for port 465' do
      result = helper.send(:detect_smtp_options, 465)
      expect(result).to eq({ ssl: true, enable_starttls_auto: false })
    end

    it 'returns STARTTLS options for port 587' do
      result = helper.send(:detect_smtp_options, 587)
      expect(result).to eq({ enable_starttls_auto: true })
    end

    it 'returns default STARTTLS options for other ports' do
      result = helper.send(:detect_smtp_options, 25)
      expect(result).to eq({ enable_starttls_auto: true })
    end

    it 'handles string port numbers' do
      result = helper.send(:detect_smtp_options, '465')
      expect(result).to eq({ ssl: true, enable_starttls_auto: false })
    end

    it 'handles common SMTP ports' do
      expect(helper.send(:detect_smtp_options, 2525)).to eq({ enable_starttls_auto: true })
      expect(helper.send(:detect_smtp_options, 25)).to eq({ enable_starttls_auto: true })
    end
  end

  describe '#render_subject' do
    it 'renders default template when subject is not provided' do
      params = base_params.dup
      params.delete(:subject)
      params[:app_name] = 'MyApp'
      params[:app_version] = '2.0.0'
      params[:build_number] = '200'

      result = helper.send(:render_subject, params)
      expect(result).to eq('[构建通知] MyApp 2.0.0 (200) 已发布')
    end

    it 'renders custom template with variables' do
      params = base_params.dup
      params[:subject] = 'New version {app_version} of {app_name} is ready!'
      params[:app_name] = 'SuperApp'
      params[:app_version] = '3.5.0'

      result = helper.send(:render_subject, params)
      expect(result).to eq('New version 3.5.0 of SuperApp is ready!')
    end

    it 'replaces build_number variable' do
      params = base_params.dup
      params[:subject] = 'Build {build_number} released'
      params[:build_number] = '999'

      result = helper.send(:render_subject, params)
      expect(result).to eq('Build 999 released')
    end

    it 'handles missing variables gracefully' do
      params = base_params.dup
      params[:subject] = 'Test {missing_var} {app_name}'
      params[:app_name] = 'TestApp'

      result = helper.send(:render_subject, params)
      expect(result).to eq('Test {missing_var} TestApp')
    end

    it 'handles subject without variables' do
      params = base_params.dup
      params[:subject] = 'Simple subject'

      result = helper.send(:render_subject, params)
      expect(result).to eq('Simple subject')
    end
  end

  describe '#render_body' do
    it 'renders HTML email with all information' do
      result = helper.send(:render_body, base_params)

      expect(result).to include('<h2>📦 新版本构建通知</h2>')
      expect(result).to include('TestApp')
      expect(result).to include('1.0.0')
      expect(result).to include('100')
      expect(result).to include('Ios')  # capitalize changes ios to Ios
      expect(result).to include('https://www.pgyer.com/abc123')
      expect(result).to include('<a href="https://www.pgyer.com/abc123" class="btn">点击下载安装</a>')
    end

    it 'escapes HTML special characters in app name' do
      params = base_params.dup
      params[:app_name] = '<script>alert("xss")</script>'

      result = helper.send(:render_body, params)
      expect(result).to include('&lt;script&gt;alert(&quot;xss&quot;)&lt;/script&gt;')
      expect(result).not_to include('<script>')
    end

    it 'includes timestamp' do
      result = helper.send(:render_body, base_params)
      expect(result).to match(/\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}/)
    end

    it 'includes CSS styles' do
      result = helper.send(:render_body, base_params)

      expect(result).to include('font-family:')
      expect(result).to include('background: #1890ff')
      expect(result).to include('border-radius: 4px')
    end

    it 'capitalizes platform name when provided' do
      params = base_params.dup
      params[:platform] = 'android'

      result = helper.send(:render_body, params)
      expect(result).to include('Android')
    end

    it 'defaults to iOS/Android when platform is not specified' do
      params = base_params.dup
      params.delete(:platform)

      result = helper.send(:render_body, params)
      expect(result).to include('iOS/Android')
    end
  end

  describe '#escape_html' do
    it 'escapes ampersand' do
      result = helper.send(:escape_html, 'Tom & Jerry')
      expect(result).to eq('Tom &amp; Jerry')
    end

    it 'escapes less than sign' do
      result = helper.send(:escape_html, '<tag>')
      expect(result).to eq('&lt;tag&gt;')
    end

    it 'escapes greater than sign' do
      result = helper.send(:escape_html, 'a > b')
      expect(result).to eq('a &gt; b')
    end

    it 'escapes double quotes' do
      result = helper.send(:escape_html, 'say "hello"')
      expect(result).to eq('say &quot;hello&quot;')
    end

    it 'escapes single quotes' do
      result = helper.send(:escape_html, "it's")
      expect(result).to eq('it&#39;s')
    end

    it 'handles multiple special characters' do
      result = helper.send(:escape_html, '<div class="test">Tom & Jerry\'s</div>')
      expect(result).to eq('&lt;div class=&quot;test&quot;&gt;Tom &amp; Jerry&#39;s&lt;/div&gt;')
    end

    it 'handles empty string' do
      result = helper.send(:escape_html, '')
      expect(result).to eq('')
    end

    it 'handles nil value' do
      result = helper.send(:escape_html, nil)
      expect(result).to eq('')
    end

    it 'does not escape normal characters' do
      result = helper.send(:escape_html, 'Hello World 123')
      expect(result).to eq('Hello World 123')
    end

    it 'handles Unicode characters' do
      result = helper.send(:escape_html, '你好 世界 📦')
      expect(result).to eq('你好 世界 📦')
    end
  end

  describe '#determine_platform' do
    it 'capitalizes platform from params' do
      params = { platform: 'ios' }
      result = helper.send(:determine_platform, params)
      expect(result).to eq('Ios')
    end

    it 'capitalizes platform name' do
      params = { platform: 'android' }
      result = helper.send(:determine_platform, params)
      expect(result).to eq('Android')
    end

    it 'defaults to iOS/Android when platform is missing' do
      params = {}
      result = helper.send(:determine_platform, params)
      expect(result).to eq('iOS/Android')
    end
  end
end
