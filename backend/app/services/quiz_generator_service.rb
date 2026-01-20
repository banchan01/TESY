class QuizGeneratorService
  include HTTParty
  
  def self.call(original, corrected)
    new(original, corrected).execute
  end
  
  def initialize(original, corrected)
    @original = original
    @corrected = corrected
    @api_key = ENV["GEMINI_KEY"]
  end

  def execute
    response = call_gpt
    parse_response(response)
  end

  private

  def call_gpt
    url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=#{@api_key}"
    
    HTTParty.post(url,
      headers: { "Content-Type" => "application/json" },
      body: {
        contents: [{
          parts: [{ text: "#{system_prompt}\n\n#{user_prompt}" }]
        }],
        generationConfig: {
          responseMimeType: "application/json"
        }
      }.to_json
    )
  end

  def system_prompt
    <<~HEREDOC
      You are an expert English tutor creating a fill-in-the-blank quiz for a student.
      
      Compare the User's Original (incorrect) sentence and the Corrected sentence.
      Identify the most critical errors based on Vocabulary, Expression, or Grammar.

      **Task**:
      - Create a `quiz_text` based on the **CORRECTED** sentence.
      - Replace the key word(s) or phrase(s) with `____` (exactly four underscores).
      - You can create one or multiple blanks if necessary.
      - **CRITICAL**: The number of `____` in `quiz_text` MUST EXACTLY MATCH the number of items in the `answers` array.
      - Provide the `answers` for the blanks in order.
      - Identify the primary `type` of error (Vocabulary, Expression, or Grammar).
      - **Explanation**: Provide an **ULTRA-CONCISE** one-sentence explanation in **KOREAN**. It should satisfy the following:
          - Style: Friendly teacher-to-student tone (e.g., "~할 때는 ~라고 쓰는 게 더 자연스러워요").
          - Length: Strictly **ONE sentence**.
          - Content: Focus on the most practical takeaway for the user.

      **Constraints**:
      - Focus ONLY on significant improvements.
      - Do not include brackets like `[____]`. Just use `____`.

      **Output Format**:
      Return ONLY a valid JSON object:
      {
        "quiz_text": "The sentence with ____ blanks.",
        "answers": ["answer1", "answer2"],
        "type": "Grammar",
        "explanation": "~할 때는 ~라고 표현하는 게 더 자연스러워요!"
      }
    HEREDOC
  end

  def user_prompt
    "Original: #{@original}\nCorrected: #{@corrected}"
  end

  def parse_response(response)
    begin
      content = response.dig("candidates", 0, "content", "parts", 0, "text")
      return fallback_result unless content

      result = JSON.parse(content)
      quiz_text = result["quiz_text"] || ""
      # [____] 형태가 오면 ____로 치환 (브라켓 제거)
      quiz_text = quiz_text.gsub(/\[(____+)\]/, '\1')
      
      answers = result["answers"] || []
      
      # 빈칸 개수와 정답 개수 검증
      blank_count = quiz_text.scan(/____+/).size
      if blank_count != answers.size
        Rails.logger.warn("QuizGeneratorService: Blank count mismatch. Blanks: #{blank_count}, Answers: #{answers.size}")
        return fallback_result
      end

      {
        quiz_text: quiz_text,
        answers: answers,
        type: result["type"] || "Correction",
        explanation: result["explanation"]
      }
    rescue JSON::ParserError, StandardError => e
      Rails.logger.error("QuizGeneratorService Error: #{e.message}")
      fallback_result
    end
  end

  def fallback_result
    {
      quiz_text: @corrected,
      answers: [],
      type: "Correction"
    }
  end
end