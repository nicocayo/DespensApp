class DarkModeController < ApplicationController
  def update
    session[:dark_mode] = session[:dark_mode] ? nil : true
    redirect_back(fallback_location: root_path)
  end
end
