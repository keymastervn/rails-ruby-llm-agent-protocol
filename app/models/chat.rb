class Chat < ApplicationRecord
  # Includes methods like ask, with_tool, with_instructions, etc.
  # Automatically persists associated messages and tool calls.
  acts_as_chat # Assumes Message and ToolCall model names

  # --- Add your standard Rails model logic below ---
  belongs_to :user
  has_many :messages, dependent: :destroy

  validates :user_id, presence: true
  validates :model_id, presence: true # Example

  # Broadcast message creations to the chat channel
  broadcasts_to ->(chat) { [chat, "messages"] }
end
