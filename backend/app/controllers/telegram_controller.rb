class TelegramController < ApplicationController
    skip_before_action :verify_authenticity_token, raise: false
    def receive
        if params[:inline_query]
            query_id = params[:inline_query][:id]
            user_text = params[:inline_query][:query]
            telegram_user_id = params[:inline_query][:from][:id]

            return head :ok unless user_text.end_with?("/help")

            actual_query = user_text.delete_suffix("/help").strip
            # /help 치고 아무내용 없을때 return
            return head :ok if actual_query.empty?

            # telegram_user_id : query_id 캐시 저장 (2분간)
            Rails.cache.write("latest_inline_query:#{telegram_user_id}", query_id, expires_in: 2.minute)

            # 디바운싱 1초간
            InlineCorrectionJob.set(wait: 1.second).perform_later(query_id, actual_query, telegram_user_id)
        
        # 사용자가 리스트에서 말풍선 클릭 했을 때
        elsif params[:chosen_inline_result]
            handle_chosen_result(params[:chosen_inline_result])

        # 회원가입 코드 제출
        elsif params[:message] && params[:message][:text].to_s.start_with?("/code")
            handle_auth_verification(params[:message])
        end

        head :ok
    end

    private

    def handle_auth_verification(msg)
        auth_code = msg[:text].split(" ").last
        telegram_username = "#{msg[:from][:username]}"
        telegram_id = msg[:from][:id]

        user = User.find_by(telegram_username: telegram_username, auth_code: auth_code)

        if user
            user.update(is_verified: true)
            send_telegram_message(telegram_id, "인증 성공! 사이트로 돌아가 회원가입을 완료하세요!")
        else
            send_telegram_message(telegram_id, "정보가 일치하지 않습니다.")
        end
    end

    def handle_chosen_result(result)
        result_id = result[:result_id]
        telegram_username = result[:from][:username]
        
        # 캐시에서 original_text, corrected_text, answer_translation 가져오기
        cache_data = Rails.cache.read("inline_result:#{result_id}")
        
        unless cache_data
            puts "캐시가 존재하지 않습니다."
            return
        end

        # 유저 찾기
        user = User.find_by(telegram_username: telegram_username)

        if user
            review = QuizContent.create(
                user: user,
                original_text: cache_data[:original_text],
                corrected_text: cache_data[:corrected_text],
                answer_translation: cache_data[:translation]
            )

            # 비동기 백그라운드 작업 실행
            QuizGenerateJob.perform_later(review.id)
        else
            puts "등록되지 않은 사용자 입니다."
        end
    end

    def send_telegram_message(chat_id, text)
        token = ENV["TELEGRAM_BOT_TOKEN"]
        url = "https://api.telegram.org/bot#{token}/sendMessage"
        HTTParty.post(url, body: { chat_id: chat_id, text: text })
    end
end
