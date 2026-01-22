Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  scope '/api' do
    post "/webhook", to: "telegram#receive"
    # 회원가입 인증코드 요청
    post "/registration/initiate", to: "users#verify_req"
    # 회원가입 인증여부 확인
    get "/registration/status", to: "users#check_verifying_status"
    # 회원가입
    post "/signup", to: "users#signup"
    # 회원탈퇴
    post "/quit", to: "users#quit"

    # 로그인
    post "/login", to: "sessions#create"
    # 로그아웃
    delete "/logout", to: "sessions#destroy"
    # 세션 확인
    get "/me", to: "sessions#me"

    # 문제 목록 로드
    get "/quiz_list", to: "quiz#quiz_list_req"
    # 문제 세부사항 로드
    get "/quiz_detail", to: "quiz#quiz_detail_req"
  end


  # Defines the root path route ("/")
  # root "posts#index"
end
