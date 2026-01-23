class InlineCorrectionJob < ApplicationJob
  queue_as :default

  def perform(query_id, user_text, telegram_user_id)
    latest_query_id = Rails.cache.read("latest_inline_query:#{telegram_user_id}")    
    # 실행 시점에 최신 요청 가져오기
    if latest_query_id != query_id
      return
    end

    puts "Processing active query: #{query_id}"

    # gemini 요청
    gpt_data = ask_gpt(user_text)
    ai_response = gpt_data[:corrected_text]
    translation = gpt_data[:translation]

    # 결과 Unique id 생성
    result_id = Time.now.to_i.to_s

    # 퀴즈 생성용 데이터 캐싱
    cache_data = {
      original_text: user_text,
      corrected_text: ai_response,
      translation: translation
    }
    Rails.cache.write("inline_result:#{result_id}", cache_data, expires_in: 1.hour)

    # 텔레그램 응답 전송
    results = [ {
      type: "article",
      id: result_id,
      title: "✨ 교정된 문장 보내기",
      description: "#{ai_response}\n해석 : #{translation}",
      input_message_content: {
        message_text: ai_response
      }
    } ]

    send_telegram_answer(query_id, results)
  end

  private

  def ask_gpt(text)
    api_key = ENV["GEMINI_KEY"]
    
    system_prompt = <<~PROMPT
      You are a professional English teacher.
      Your task is to correct the user's English sentence to make it sound more natural and grammatically correct while preserving the original meaning.
      
      Instructions:
      1. **Abbreviations**:
        Informal abbreviations or shorthand expressions commonly used in casual English must NOT be treated as errors solely because they are abbreviations.
        All such abbreviations MUST be expanded into their standard full forms in the 'corrected_text'.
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

    puts "Gemini Response: #{response.body}"
    content = response.dig("candidates", 0, "content", "parts", 0, "text")
    
    # gemini 답변 json 파싱
    begin
        data = JSON.parse(content || "{}")
        {
            corrected_text: data["corrected_text"] || text,
            translation: data["translation"] || ""
        }
    rescue => e
        puts "JSON Parse Error: #{e.message}"
        { corrected_text: text, translation: "" }
    end
  end

  # 사용자에게 popup으로 결과 전송
  def send_telegram_answer(query_id, results)
    token = ENV["TELEGRAM_BOT_TOKEN"]
    url = "https://api.telegram.org/bot#{token}/answerInlineQuery"

    response = HTTParty.post(url, body: {
        inline_query_id: query_id,
        results: results.to_json,
        cache_time: 0
    })
    puts "Telegram Response: #{response.body}"
  end
end
