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
      Identify the most critical errors based on these three criteria:
      1. **Vocabulary**: The user used a wrong word, and the corrected word is more precise in this context.
      2. **Expression**: The user's phrasing was unnatural (e.g., Konglish or awkward idiom), and the corrected version is more natural.
      3. **Grammar**: The user made a grammatical mistake (tense, preposition, article, etc.).

      **Task**:
      - Create a `quiz_text` based on the **CORRECTED** sentence.
      - Replace the key word(s) or phrase(s) that correct the user's error with `[____]`.
      - You can create one or multiple blanks if necessary, but focus on the most important learning points.
      - Provide the `answers` for the blanks in order.
      - Identify the primary `type` of error (Vocabulary, Expression, or Grammar).

      **Constraints**:
      - **Ignore Minor Errors**: Do NOT create a quiz for simple typos, capitalization changes, or punctuation differences. Focus ONLY on significant improvements in vocabulary, expression, or grammar.
      - If the only differences are minor (e.g., lowercase vs uppercase, missing period), return the corrected sentence as `quiz_text` without any blanks (answers array will be empty).

      **Output Format**:
      Return ONLY a valid JSON object:
      {
        "quiz_text": "The sentence with [____] blanks.",
        "answers": ["answer1", "answer2"],
        "type": "Vocabulary"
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
      
      {
        quiz_text: result["quiz_text"],
        answers: result["answers"],
        type: result["type"]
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