class Admin::SettingsController < Admin::BaseController
  KEYS = %w[expert_name expert_title support_email business_name business_address gstin emergency_numbers disclaimer].freeze
  def show; end
  def update
    KEYS.each { |k| Setting.set(k, params.dig(:settings, k).to_s.strip) if params[:settings]&.key?(k) }
    redirect_to admin_settings_path, notice: "Settings saved."
  end
end
