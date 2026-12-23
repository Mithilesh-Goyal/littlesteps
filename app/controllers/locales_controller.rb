class LocalesController < ApplicationController
  def update
    loc = params[:locale].to_s
    return redirect_back(fallback_location: root_path) unless %w[en hi].include?(loc)
    session[:locale] = loc
    current_user&.update_column(:locale, loc)
    redirect_back fallback_location: root_path
  end
end
