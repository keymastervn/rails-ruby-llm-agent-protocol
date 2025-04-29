class Message < ApplicationRecord
  belongs_to :chat_thread
  belongs_to :tool_call, optional: true

  acts_as_message

  broadcasts_to ->(message) { [message.chat_thread, "messages"] }

  validates :content, presence: true
  validates :role, presence: true, inclusion: { in: %w[user assistant] }

  # Helper to broadcast chunks during streaming
  def broadcast_append_chunk(chunk_content)
    broadcast_append_to [ chat_thread, "messages" ], # Target the stream
      target: dom_id(self, "content"), # Target the content div inside the message frame
      html: chunk_content # Append the raw chunk
  end
end
