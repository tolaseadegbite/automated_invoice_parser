Rails.application.configure do
  MissionControl::Jobs.http_basic_auth_user = Rails.application.credentials.dig(:mission_control, :username)
  MissionControl::Jobs.http_basic_auth_password = Rails.application.credentials.dig(:mission_control, :password)
end
