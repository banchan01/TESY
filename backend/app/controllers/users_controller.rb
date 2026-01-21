class UsersController < ApplicationController
    # bot에게 입력할 auth_code를 요청
    def verify_req
        # Request Auth Code 단계에서 중복 체크
        existing_user = User.find_by(username: user_params[:username])
        existing_telegram = User.find_by(telegram_username: user_params[:telegram_username])

        if existing_user
            render json: { errors: ["Username already exists"] }, status: :unprocessable_entity
            return
        end

        if existing_telegram
            render json: { errors: ["Telegram ID already exists"] }, status: :unprocessable_entity
            return
        end

        # Redis에 auth_code 임시저장
        auth_code = SecureRandom.hex(3)
        user_data = user_params.merge(auth_code: auth_code, is_verified: false)

        # Username : User Data
        Rails.cache.write("signup_pending_user:#{user_data[:username]}", user_data, expires_in: 3.minutes)
        
        # Auth Code : Username 
        Rails.cache.write("signup_auth_code:#{auth_code}", user_data[:username], expires_in: 3.minutes)

        render json: { 
            auth_code: auth_code, 
            username: user_data[:username], 
            telegram_username: user_data[:telegram_username] 
        }, status: :ok
    end

    # 인증된 사용자 인지 확인
    def check_verifying_status
        # Redis에서 확인
        cached_user = Rails.cache.read("signup_pending_user:#{params[:username]}")
        
        if cached_user
            render json: { is_verified: cached_user[:is_verified] }, status: :ok
        else
            render json: { error: "인증 요청 정보를 찾을 수 없습니다." }, status: :not_found
        end
    end

    # 최종 회원가입
    def signup
        username = params[:user][:username]
        cached_user = Rails.cache.read("signup_pending_user:#{username}")

        if cached_user.nil?
            render json: { error: "유효하지 않은 가입 요청입니다.", status: :not_found }
        elsif cached_user[:is_verified]
            # DB 저장
            @user = User.new(cached_user)
            @user.is_verified = true
            
            if @user.save
                # 캐시 삭제
                Rails.cache.delete("signup_pending_user:#{username}")
                Rails.cache.delete("signup_auth_code:#{cached_user[:auth_code]}")
                
                render json: {
                    message: "회원가입이 완료되었습니다!",
                    user: { username: @user.username },
                    status: :ok
                }
            else
                render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
            end
        else
            render json: { error: "텔레그램 인증이 완료되지 않았습니다.", status: :forbidden }
        end
    end

    # 회원 탈퇴
    def quit
        @user = User.find_by(username: user_params[:username])

        if @user.nil?
            render json: { error: "존재하지 않는 회원입니다.", status: :not_found }
        else
            @user.destroy
            render json: {
                message: "회원탈퇴가 완료되었습니다.",
                status: :ok
            }
        end
    end

    private
    def user_params
        params.require(:user).permit(
            :username,
            :password,
            :password_confirmation,
            :telegram_username,
        )
    end
end
