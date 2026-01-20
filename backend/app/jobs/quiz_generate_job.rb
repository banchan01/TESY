# 비동기 작업을 수행하는 job
class QuizGenerateJob < ApplicationJob
  queue_as :default

  def perform(review_content_id)
    # db에서 객체 가져옴
    review = QuizContent.find_by(id: review_content_id)
    return unless review

    # 문맥 추론 (이전 대화 예측)
    puts "문맥 분석 시작"
    context_data = ask_gpt_context(review.original_text, review.corrected_text)
    
    # 퀴즈 생성
    puts "퀴즈 생성 시작"
    quiz_result = QuizGeneratorService.call(review.original_text, review.corrected_text)

    # 결과 업데이트
    context_message = context_data["context"] || "문맥 파악 실패"

    review.update(
      context_message: context_message,
      category: quiz_result[:type] || "Grammar",
      quiz_text: quiz_result[:quiz_text],
      quiz_answer: quiz_result[:answers],
      explanation: quiz_result[:explanation]
    )
    
    puts "분석 완료 - 문맥: #{context_message} / 카테고리: #{quiz_result[:type]} / 퀴즈: #{quiz_result[:quiz_text]}"
  end

  private

  def ask_gpt_context(original, corrected)
    api_key = ENV["GEMINI_KEY"]
      system_prompt = <<~PROMPT
      ### Role: Context Reconstruction Engine
      You are an expert at inferring the most natural **"Preceding Utterance"** (Speaker A's line) given a user's response (Speaker B's line).

      ### Task:
      1. Analyze the User's [Current Response] (Speaker B).
      2. Generate the **'Preceding Utterance'** (Speaker A) based on the speaker's tone, emotion, and information.
      3. Ensure the context **logically perfectly leads to** the [Current Response] (e.g., Gratitude <- Reward/Praise, Refusal <- Invitation/Request).

      ### Examples:
      - [User Response]: "Really? Thank you! I'll work even harder."
      - [Preceding Utterance]: "Minchan, due to the success of this project, you will receive a special bonus."

      - [User Response]: "That might be difficult. I already have plans."
      - [Preceding Utterance]: "Shall we discuss the proposal over dinner after work today?"

      ### Output Format:
      Return ONLY a valid JSON object:
      {
        "context": "The natural preceding sentence from Speaker A"
      }
      PROMPT

    url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=#{api_key}"

    response = HTTParty.post(url,
        headers: { "Content-Type" => "application/json" },
        body: {
            contents: [{
                parts: [{ text: "#{system_prompt}\n\nOriginal: #{original}\nCorrected: #{corrected}" }]
            }],
            generationConfig: {
                responseMimeType: "application/json"
            }
        }.to_json
    )

    content = response.dig("candidates", 0, "content", "parts", 0, "text")
    JSON.parse(content) rescue { "context" => "문맥 파악 실패" }
  end

  
end
