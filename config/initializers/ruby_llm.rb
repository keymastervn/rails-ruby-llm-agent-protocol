require 'dotenv/load'

RubyLLM.configure do |config|
  # Load API keys from environment variables
  # Add keys ONLY for providers you intend to use
  config.openai_api_key = ENV.fetch('OPENAI_API_KEY', nil)
  # config.anthropic_api_key = ENV.fetch('ANTHROPIC_API_KEY', nil)
  # config.google_api_key = ENV.fetch('GOOGLE_API_KEY', nil)
  # ... add other providers as needed

  # You can also set default model IDs here if desired
  # config.default_chat_model_id = "gpt-4o"
  # config.default_embedding_model_id = "text-embedding-3-small"
  # config.default_image_model_id = "dall-e-3"
end