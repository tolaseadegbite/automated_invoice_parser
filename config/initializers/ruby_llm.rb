require "ruby_llm/schema"

RubyLLM.configure do |config|
  config.use_new_acts_as = true
  config.gemini_api_key = Rails.application.credentials.gemini_api_key
end
