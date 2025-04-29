Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2, ENV['GOOGLE_CLIENT_ID'], ENV['GOOGLE_CLIENT_SECRET'], {
    scope: 'email,profile',
    prompt: 'select_account',
    image_aspect_ratio: 'square',
    image_size: 50
  }
end


# Fix Protocol Mismatch for redirect_uri
OmniAuth.config.full_host = Rails.env.production? ? 'https://your-domain.com' : 'http://localhost:3000'

# Allow both GET and POST requests
OmniAuth.config.allowed_request_methods = [:get, :post]
OmniAuth.config.silence_get_warning = true