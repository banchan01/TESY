class SessionsController < ApplicationController
  # 로그인  
  def create
      user = User.find_by(username: params[:username])

      if user.nil?
        render json: { message: "유저 정보가 없습니다." }, status: :unauthorized
        return
      end

      if user.authenticate(params[:password])
        session[:user_id] = user.id
        render json: { message: "로그인 성공", user: user.username, telegram_username: user.telegram_username }, status: :ok
      else
        render json: { error: "비밀번호가 일치하지 않습니다." }, status: :unauthorized
      end
  end

  # 로그아웃
  def destroy
      session[:user_id] = nil
      render json: { message: "로그아웃 완료" }, status: :ok
  end

  # 세션 확인
  def me
    if session[:user_id]
      user = User.find_by(id: session[:user_id])
      if user
        render json: {username: user.username, telegram_username: user.telegram_username}, status: :ok
      else
        session[:user_id] = nil
        render json: {error: "유저 정보가 없습니다."}, status: :unauthorized
      end
    else
      render json: {error: "세션이 존재하지 않습니다.."}, status: :unauthorized
    end
  end
end
