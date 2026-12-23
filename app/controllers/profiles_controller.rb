class ProfilesController < ApplicationController
  before_action :require_parent!

  def show
    @payments = current_user.payments.successful.count
    @consultations = current_user.consultations.count
  end

  def edit; end

  def update
    attrs = params.require(:user).permit(:name, :phone, :city, :relation, :locale, :avatar)
    if attrs[:avatar].present? && (!attrs[:avatar].content_type.to_s.in?(Message::IMAGE_TYPES) || attrs[:avatar].size > 3.megabytes)
      current_user.errors.add(:avatar, "must be an image under 3 MB")
      return render :edit, status: :unprocessable_entity
    end
    if current_user.update(attrs)
      redirect_to profile_path, notice: "Profile updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def request_deletion
    current_user.request_deletion!
    redirect_to profile_path, notice: "Deletion requested. We will erase your and your children's data and confirm by email/notification within 30 days."
  end

  def cancel_deletion
    current_user.update!(deletion_requested_at: nil)
    redirect_to profile_path, notice: "Deletion request withdrawn."
  end
end
