require "rails_helper"

RSpec.describe "Chat", type: :request do
  let!(:admin) { create(:admin) }
  let(:parent) { create(:user) }
  let(:stranger) { create(:user) }
  let(:consultation) { create(:payment, user: parent).complete!(razorpay_payment_id: "pay_#{SecureRandom.hex(3)}") }

  def png_upload = Rack::Test::UploadedFile.new(StringIO.new("\x89PNG\r\n\x1a\n".b + "\x00" * 40), "image/png", original_filename: "a.png")

  it "lets the owner and the admin read; hides it from other parents and anonymous users" do
    sign_in parent
    get chat_path(consultation); expect(response).to have_http_status(:ok)
    sign_out parent
    sign_in stranger
    get chat_path(consultation); expect(response).to have_http_status(:not_found)
    sign_out stranger
    sign_in admin
    get admin_chat_path(consultation); expect(response).to have_http_status(:ok)
    sign_out admin
    get chat_path(consultation); expect(response).to redirect_to(new_user_session_path)
  end

  it "posts text messages, notifies the other side, and tracks read receipts" do
    sign_in parent
    post consultation_messages_path(consultation), params: { message: { body: "Hello expert" } }, as: :json
    expect(response).to have_http_status(:created)
    msg = Message.last
    expect(msg).to have_attributes(kind: "text", sender_id: parent.id, read_at: nil)
    expect(admin.notifications.where(kind: "chat").count).to eq(1)
    expect(consultation.unread_count_for(admin)).to eq(1)
    consultation.mark_read_for!(admin)
    expect(msg.reload.read_at).to be_present
    expect(consultation.pending_reply?).to be true
  end

  it "does not let a stranger post into someone else's chat" do
    sign_in stranger
    post consultation_messages_path(consultation), params: { message: { body: "hi" } }, as: :json
    expect(response).to have_http_status(:not_found)
    expect(Message.where(kind: "text").count).to eq(0)
  end

  it "blocks new messages once expired or closed, but keeps history readable" do
    consultation.update!(expires_at: 1.minute.ago)
    sign_in parent
    post consultation_messages_path(consultation), params: { message: { body: "late" } }, as: :json
    expect(response).to have_http_status(:unprocessable_entity)
    get chat_path(consultation); expect(response).to have_http_status(:ok)
  end

  it "accepts an image, rejects disguised or unsupported files" do
    sign_in parent
    post consultation_messages_path(consultation), params: { message: { body: "rash", file: png_upload } }
    expect(Message.last.kind).to eq("image")
    exe = Rack::Test::UploadedFile.new(StringIO.new("MZ\x90\x00 exe"), "image/png", original_filename: "x.png")
    post consultation_messages_path(consultation), params: { message: { file: exe } }, headers: { "Accept" => "application/json" }
    expect(response).to have_http_status(:unprocessable_entity)
    sh = Rack::Test::UploadedFile.new(StringIO.new("#!/bin/sh"), "application/x-sh", original_filename: "x.sh")
    post consultation_messages_path(consultation), params: { message: { file: sh } }, headers: { "Accept" => "application/json" }
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "serves attachments only to the two participants" do
    sign_in parent
    post consultation_messages_path(consultation), params: { message: { file: png_upload } }
    msg = Message.last
    get message_file_path(msg); expect(response).to have_http_status(:found)
    sign_out parent
    sign_in stranger
    get message_file_path(msg); expect(response).to have_http_status(:not_found)
    sign_out stranger
    get message_file_path(msg); expect(response).to redirect_to(new_user_session_path)
  end

  it "searches within a conversation" do
    Message.create!(consultation: consultation, sender: parent, body: "banana puree question")
    Message.create!(consultation: consultation, sender: admin, body: "try ragi")
    sign_in parent
    get chat_path(consultation, q: "banana")
    expect(response.body).to include("banana puree question")
    expect(response.body).not_to include("try ragi")
  end
end
