class PackagesController < ApplicationController
  before_action :require_parent!
  def index
    @packages = Package.active
    @active = current_user.consultations.open_now.first
  end
end
