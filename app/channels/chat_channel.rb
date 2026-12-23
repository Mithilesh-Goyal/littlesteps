# Ephemeral chat signals only (typing, presence). Messages themselves flow via Turbo Streams
# from the Message model and are never sent through this channel.
class ChatChannel < ApplicationCable::Channel
  def subscribed
    @consultation = find_consultation
    return reject unless @consultation
    stream_from stream_name
    transmit_presence("hello")
  end

  def unsubscribed
    transmit_presence("bye") if @consultation
  end

  def present = transmit_presence("present")
  def typing = transmit_presence("typing")

  private

  def find_consultation
    id = params[:consultation_id].to_i
    current_user.admin? ? Consultation.find_by(id: id) : current_user.consultations.find_by(id: id)
  end

  def stream_name = "chat_signals_#{@consultation.id}"

  def role = current_user.admin? ? "admin" : "parent"

  def transmit_presence(type)
    ActionCable.server.broadcast(stream_name, { type: type, role: role })
  end
end
