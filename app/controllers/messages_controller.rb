class MessagesController < ApplicationController
  include ActionController::Live

  def create
    @chat = Chat.find(params[:chat_id])
    @message = @chat.messages.build(message_params.merge(role: 'user'))

    if @message.save
      # Get AI response
      begin
        chat_service = RubyLLM.chat
        response = chat_service.ask(@message.content)
        
        # Create and save AI's response
        @ai_message = @chat.messages.create!(
          content: response.content,
          role: 'assistant'
        )

        render json: { 
          user_message: @message,
          ai_message: @ai_message
        }
      rescue => e
        Rails.logger.error "RubyLLM Error: #{e.message}"
        render json: { error: "Failed to get response from AI service." }, status: :internal_server_error
      end
    else
      render json: { error: @message.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def stream
    @chat = Chat.find(params[:chat_id])
    user_message = params[:message]

    if user_message.blank?
      response.stream.write "event: error\ndata: {\"error\": \"Message cannot be blank\"}\n\n"
      response.stream.close
      return
    end

    # Set headers for SSE
    response.headers['Content-Type'] = 'text/event-stream'
    response.headers['Last-Modified'] = Time.now.httpdate
    response.headers['Cache-Control'] = 'no-cache'
    response.headers.delete('Rack-Cache')
    response.headers.delete('ETag')

    begin
      # Create and save user's message
      @user_message = @chat.messages.create!(
        content: user_message,
        role: 'user'
      )

      chat_service = RubyLLM.chat
      chat_service.ask(user_message) do |chunk|
        if chunk&.content.present?
          sse_data = { content: chunk.content }.to_json
          response.stream.write "data: #{sse_data}\n\n"
        end
      end

      # After streaming is complete, create the full AI message
      @ai_message = @chat.messages.create!(
        content: response.content,
        role: 'assistant'
      )
    rescue => e
      Rails.logger.error "RubyLLM Streaming Error: #{e.message}\n#{e.backtrace.join("\n")}"
      error_data = { error: "Failed to get streaming response from AI service." }.to_json
      response.stream.write "event: error\ndata: #{error_data}\n\n"
    ensure
      response.stream.close
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end
end 