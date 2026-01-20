class ApplicationController < ActionController::API
    def current_user
      @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    end

    def is_logged_in
      current_user.present?
    end
end
