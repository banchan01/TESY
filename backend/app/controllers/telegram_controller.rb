class TelegramController < ApplicationController
    skip_before_action :verify_authenticity_token, raise: false
    def receive
        if params[:inline_query]
            query_id = params[:inline_query][:id]
            user_text = params[:inline_query][:query]

            return head :ok unless user_text.end_with?("help")

            actual_query = user_text.delete_suffix("/help").strip

            ai_response = ask_gpt(actual_query)

            # 결과 ID 생성
            result_id = Time.now.to_i.to_s

            # 캐시에 분석할 대상 저장
            cache_data = {
                original_text: actual_query,
                corrected_text: ai_response
            }
            Rails.cache.write("inline_result:#{result_id}", cache_data, expires_in: 1.hour)

            results = [ {
                type: "article",
                id: result_id,
                title: "✨ 교정된 문장 보내기",
                description: ai_response,
                input_message_content: {
                    message_text: ai_response
                }
            } ]

            token = ENV["TELEGRAM_BOT_TOKEN"]
            url = "https://api.telegram.org/bot#{token}/answerInlineQuery"

            response_from_telegram = HTTParty.post(url, body: {
                inline_query_id: query_id,
                results: results.to_json,
                cache_time: 0
            })

            puts "------- 텔레그램 API 응답 결과 -------"
            p response_from_telegram.parsed_response
            puts "------------------------------------"
        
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
        
        # 캐시에서 original_text, corrected_text 가져오기
        cache_data = Rails.cache.read("inline_result:#{result_id}")
        
        unless cache_data
            puts "캐시가 존재하지 않습니다."
            return
        end

        # 유저 찾기
        user = User.find_by(telegram_username: telegram_username)

        if user
            review = ReviewContent.create(
                user: user,
                original_text: cache_data[:original_text],
                corrected_text: cache_data[:corrected_text]
            )

            # 비동기 백그라운드 작업 실행
            QuizGenerateJob.perform_later(review.id)
        else
            puts "등록되지 않은 사용자 입니다."
        end
    end

    public

    def ask_gpt(text)
        api_key = ENV["GPT_KEY"]
        response = HTTParty.post("https://api.openai.com/v1/chat/completions",
            headers: {
                "Content-Type" => "application/json",
                "Authorization" => "Bearer #{api_key}"
            },
            body: {
                model: "gpt-5-nano",
                messages: [
                    { role: "system", content: "문법적으로 혹은 문맥 상 어색한 표현이 있으면 고쳐. 다른 말 하지말고 고친 문장만 출력해" },
                    { role: "user", content: text }
                ]
                }.to_json
        )

        puts "======= OpenAI 응답 로그 ======="
        p "HTTP 상태 코드: #{response.code}"

        ai_content = response.dig("choices", 0, "message", "content")
        puts "최종 추출된 문장: #{ai_content}"
        puts "==============================="

        ai_content || "죄송해요, 답변을 생성하지 못했어요."
    end

    def send_telegram_message(chat_id, text)
        token = ENV["TELEGRAM_BOT_TOKEN"]
        url = "https://api.telegram.org/bot#{token}/sendMessage"
        HTTParty.post(url, body: { chat_id: chat_id, text: text })
    end
end
