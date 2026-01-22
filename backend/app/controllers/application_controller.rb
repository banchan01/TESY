class ApplicationController < ActionController::API
    # CSRF토큰이 없는 요청은 세션을 비워서 처리
    protect_from_forgery with: :null_session

    def current_user
      @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    end

    def is_logged_in
      current_user.present?
    end
end
