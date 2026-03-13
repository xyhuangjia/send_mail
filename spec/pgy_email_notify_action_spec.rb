require 'spec_helper'

describe Fastlane::Actions::PgyEmailNotifyAction do
  let(:valid_params) do
    {
      smtp_server: 'smtp.example.com',
      smtp_port: 465,
      smtp_username: 'test@example.com',
      smtp_password: 'password123',
      to_addresses: 'recipient@example.com',
      app_name: 'TestApp',
      app_version: '1.0.0',
      build_number: '100',
      download_url: 'https://www.pgyer.com/abc123'
    }
  end

  describe '#run' do
    it 'prints a start message' do
      expect(Fastlane::UI).to receive(:message).with("开始发送邮件通知...")
      expect(Fastlane::UI).to receive(:success).with("邮件发送成功！")

      helper_instance = double("Helper")
      allow(Fastlane::Helper::PgyEmailNotifyHelper).to receive(:new).and_return(helper_instance)
      allow(helper_instance).to receive(:send_email).with(valid_params)

      Fastlane::Actions::PgyEmailNotifyAction.run(valid_params)
    end

    it 'calls helper to send email' do
      helper_instance = double("Helper")
      allow(Fastlane::Helper::PgyEmailNotifyHelper).to receive(:new).and_return(helper_instance)
      expect(helper_instance).to receive(:send_email).with(valid_params)

      allow(Fastlane::UI).to receive(:message)
      allow(Fastlane::UI).to receive(:success)

      Fastlane::Actions::PgyEmailNotifyAction.run(valid_params)
    end
  end

  describe '#description' do
    it 'returns a description' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.description).to eq("在 App 上传到蒲公英后发送邮件通知")
    end
  end

  describe '#details' do
    it 'returns detailed description' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.details).to eq("使用 SMTP 协议发送邮件，支持 iOS 和 Android 平台")
    end
  end

  describe '#authors' do
    it 'returns the authors' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.authors).to eq(["Your Name"])
    end
  end

  describe '#is_supported?' do
    it 'supports iOS platform' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.is_supported?(:ios)).to eq(true)
    end

    it 'supports Android platform' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.is_supported?(:android)).to eq(true)
    end

    it 'supports Mac platform' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.is_supported?(:mac)).to eq(true)
    end

    it 'supports all platforms' do
      expect(Fastlane::Actions::PgyEmailNotifyAction.is_supported?(:any_platform)).to eq(true)
    end
  end

  describe '#available_options' do
    it 'returns all available options' do
      options = Fastlane::Actions::PgyEmailNotifyAction.available_options

      expect(options).to be_an(Array)
      expect(options.size).to eq(11)
    end

    it 'includes required smtp_server option' do
      options = Fastlane::Actions::PgyEmailNotifyAction.available_options
      smtp_server_option = options.find { |opt| opt.key == :smtp_server }

      expect(smtp_server_option).not_to be_nil
      expect(smtp_server_option.optional).to eq(false)
    end

    it 'includes optional smtp_port option with default value' do
      options = Fastlane::Actions::PgyEmailNotifyAction.available_options
      smtp_port_option = options.find { |opt| opt.key == :smtp_port }

      expect(smtp_port_option).not_to be_nil
      expect(smtp_port_option.optional).to eq(true)
      expect(smtp_port_option.default_value).to eq(25)
    end

    it 'marks smtp_password as sensitive' do
      options = Fastlane::Actions::PgyEmailNotifyAction.available_options
      password_option = options.find { |opt| opt.key == :smtp_password }

      expect(password_option).not_to be_nil
      expect(password_option.sensitive).to eq(true)
    end

    it 'includes all app information options' do
      options = Fastlane::Actions::PgyEmailNotifyAction.available_options
      option_keys = options.map(&:key)

      expect(option_keys).to include(:app_name)
      expect(option_keys).to include(:app_version)
      expect(option_keys).to include(:build_number)
      expect(option_keys).to include(:download_url)
    end
  end
end
