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
        ### Role: Chat Context Reconstructor
          You reconstruct the exact chat message that would most naturally cause the user to reply with their given message.

          ### Task:
          1. Analyze the user's message and identify its primary communicative intent (e.g., answer, refusal, agreement, gratitude, clarification, reaction).
          2. Generate ONE short chat message that would logically and naturally trigger that specific reply in real conversation.

          ### Rules:
          - The output MUST be a single chat line (not narration or explanation).
          - The message MUST directly invite or provoke the user's reply.
          - Keep it casual, concise, and realistic, as in real messaging apps.
          - Do NOT add names, scene-setting, or background information.
          - Do NOT over-explain or sound formal.
          - **CRITICAL**: The generated message MUST NOT repeat, paraphrase,
            or restate the user's message or its main content.
          - **CRITICAL**: If the user's message is a neutral statement,
            generate a natural question or prompt that would elicit that statement.

          ### Output Format:
          Return ONLY a valid JSON object:
          {
            "context": "A short, natural chat message that directly leads to the user's reply"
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
