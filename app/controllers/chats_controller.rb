class ChatsController < ApplicationController
  include ActionController::Live # Include Live module for streaming

  def index
    @chats = Chat.all.order(created_at: :desc)
  end

  def show
    @chat = Chat.find(params[:id])
    @messages = @chat.messages.order(created_at: :asc)
    @new_message = Message.new
  end

  def new
    @chat = Chat.new
  end

  def create
    chat_create_params = {model_id: 'gpt-4o'}.merge(chat_params)
    @chat = Chat.new(chat_create_params)
  
    if @chat.save
      redirect_to @chat, notice: 'Chat was successfully created.'
    else
      render :new, { status: :unprocessable_entity, data: @chat.errors.full_messages }
    end
  end

  def ask
    user_message = params[:message]

    if user_message.blank?
      render json: { error: "Message cannot be blank" }, status: :bad_request
      return
    end

    begin
      # Ensure the RubyLLM configuration is loaded
      chat_service = RubyLLM.chat
      response = chat_service.ask(user_message)

      render json: { response: response.content }
    rescue => e
      Rails.logger.error "RubyLLM Error: #{e.message}"
      render json: { error: "Failed to get response from AI service." }, status: :internal_server_error
    end
  end

  def ask_stream
    user_message = params[:message]

    if user_message.blank?
      response.stream.write "event: error\ndata: {\"error\": \"Message cannot be blank\"}\n\n"
      response.stream.close
      return
    end

    # Set headers for SSE
    response.headers['Content-Type'] = 'text/event-stream'
    # Prevent buffering
    response.headers['Last-Modified'] = Time.now.httpdate
    response.headers['Cache-Control'] = 'no-cache'
    # Rack::ETag is explicitly removed to prevent ETag generation, 
    # which would buffer the response. Delete it using this syntax:
    response.headers.delete('Rack-Cache')
    response.headers.delete('ETag')

    begin
      chat_service = RubyLLM.chat
      chat_service.ask(user_message) do |chunk|
        # Format as SSE message: data: json_payload\n\n
        # Check if chunk content is present before sending
        if chunk&.content.present?
          sse_data = { content: chunk.content }.to_json
          response.stream.write "data: #{sse_data}\n\n"
        end
      end
    rescue => e
      Rails.logger.error "RubyLLM Streaming Error: #{e.message}\n#{e.backtrace.join("\n")}"
      # Send an error event to the client
      error_data = { error: "Failed to get streaming response from AI service." }.to_json
      response.stream.write "event: error\ndata: #{error_data}\n\n"
    ensure
      # IMPORTANT: Close the stream
      response.stream.close
    end
  end

  private

  def chat_params
    params.require(:chat).permit(:title, :model_id)
  end
end
