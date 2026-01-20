class TelegramController < ApplicationController
    skip_before_action :verify_authenticity_token, raise: false
    def receive
        if params[:inline_query]
            query_id = params[:inline_query][:id]
            user_text = params[:inline_query][:query]

            return head :ok unless user_text.end_with?("help")

            actual_query = user_text.delete_suffix("/help").strip

            gpt_data = ask_gpt(actual_query)
            ai_response = gpt_data[:corrected_text]
            translation = gpt_data[:translation]

            # 결과 ID 생성
            result_id = Time.now.to_i.to_s

            # 캐시에 분석할 대상 저장
            cache_data = {
                original_text: actual_query,
                corrected_text: ai_response,
                translation: translation
            }
            Rails.cache.write("inline_result:#{result_id}", cache_data, expires_in: 1.hour)

            results = [ {
                type: "article",
                id: result_id,
                title: "✨ 교정된 문장 보내기",
                description: "#{ai_response}\n(#{translation})",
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

    public

    def ask_gpt(text)
        api_key = ENV["GEMINI_KEY"]
        system_prompt = <<~PROMPT
          You are a professional English teacher.
          Your task is to correct the user's English sentence to make it sound more natural and grammatically correct while preserving the original meaning.
          
          Instructions:
          1. **Abbreviations**: Treat informal abbreviations (e.g., 'u', 'r', 'gonna', 'wanna', 'tmrw') as **valid informal English**, not errors. Simply standardize them to their full forms (e.g., 'you', 'are') in the 'corrected_text'.
          2. Identify any actual grammatical errors, awkward phrasing, or unnatural vocabulary usage designated for correction.
          3. Provide a 'corrected_text' that is natural and idiomatic.
          4. Provide a 'translation' which is a natural Korean translation of the 'corrected_text'. Avoid literal translations; use phrasing that a native Korean speaker would naturally use.
          5. If the original sentence is already perfect (or only contains valid abbreviations), return the standardized version as 'corrected_text' (or the original if no standardization is needed).
          
          Output MUST be a valid JSON object with the following structure:
          {
            "corrected_text": "The corrected English sentence",
            "translation": "자연스러운 한국어 해석"
          }
        PROMPT

        url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=#{api_key}"
        
        response = HTTParty.post(url,
            headers: { "Content-Type" => "application/json" },
            body: {
                contents: [{
                    parts: [{ text: "#{system_prompt}\n\nUser input: #{text}" }]
                }],
                generationConfig: {
                    responseMimeType: "application/json"
                }
            }.to_json
        )

        puts "======= Gemini 응답 로그 ======="
        p "HTTP 상태 코드: #{response.code}"

        content = response.dig("candidates", 0, "content", "parts", 0, "text")
        puts "추출된 JSON: #{content}"
        puts "==============================="

        begin
            data = JSON.parse(content || "{}")
            {
                corrected_text: data["corrected_text"] || text,
                translation: data["translation"] || ""
            }
        rescue => e
            puts "JSON 파싱 에러: #{e.message}"
            { corrected_text: text, translation: "" }
        end
    end

    def send_telegram_message(chat_id, text)
        token = ENV["TELEGRAM_BOT_TOKEN"]
        url = "https://api.telegram.org/bot#{token}/sendMessage"
        HTTParty.post(url, body: { chat_id: chat_id, text: text })
    end
end
