class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_consultation, only: :create

  def create
    msg = @consultation.messages.new(sender: current_user, body: params.dig(:message, :body).to_s.strip.presence)
    upload = params.dig(:message, :file)
    if upload.respond_to?(:content_type)
      kind = Message.kind_for_content_type(upload.content_type)
      return render_error("That file type isn't supported. Send an image, PDF/document or voice message.") unless kind
      msg.kind = kind
      msg.file.attach(upload)
    end
    if msg.save
      respond_to do |f|
        f.json { render json: { ok: true }, status: :created }
        f.html { redirect_to chat_destination, status: :see_other }
      end
    else
      render_error(msg.errors.full_messages.to_sentence)
    end
  end

  # Authorised file access: only the two chat participants (parent or admin) get a short-lived link.
  def file
    msg = Message.find(params[:id])
    c = msg.consultation
    raise ActiveRecord::RecordNotFound unless current_user.admin? || c.user_id == current_user.id
    raise ActiveRecord::RecordNotFound unless msg.file.attached?
    ActiveStorage::Current.url_options = { protocol: request.protocol, host: request.host, port: request.port }
    disposition = msg.kind == "document" ? :attachment : :inline
    redirect_to msg.file.blob.url(expires_in: 5.minutes, disposition: disposition), allow_other_host: true
  end

  private

  def set_consultation
    @consultation = current_user.admin? ? Consultation.find(params[:consultation_id]) : current_user.consultations.find(params[:consultation_id])
  end

  def chat_destination = current_user.admin? ? admin_chat_path(@consultation) : chat_path(@consultation)

  def render_error(text)
    respond_to do |f|
      f.json { render json: { ok: false, error: text }, status: :unprocessable_entity }
      f.html { redirect_to chat_destination, alert: text, status: :see_other }
    end
  end
end
