class UsersController < ApplicationController
    # bot에게 입력할 auth_code를 요청
    def verify_req
        @user = User.find_or_initialize_by(username: user_params[:username])
        @user.assign_attributes(user_params)
        @user.is_verified = false

        if @user.save
            render json: { auth_code: @user.auth_code, username: @user.username, telegram_username: @user.telegram_username }, status: :ok
        else
            render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
    end

    # 인증된 사용자 인지 확인
    def check_verifying_status
        @user = User.find_by(username: params[:username])
        if @user
            render json: { is_verified: @user.is_verified }, status: :ok
        else
            render json: { error: "유저를 찾을 수 없음" }, status: :not_found
        end
    end

    # 최종 회원가입
    def signup
        @user = User.find_by(username: user_params[:username])

        if @user.nil?
            render json: { error: "유저를 찾을 수 없습니다.", status: :not_found }
        elsif @user.is_verified
            render json: {
                message: "회원가입이 최종 완료되었습니다! 이제 로그인할 수 있습니다.",
                user: { username: @user.username },
                status: :ok
            }
        else
            render json: { error: "텔레그램 인증이 아직 완료되지 않았습니다.", status: :forbidden }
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
