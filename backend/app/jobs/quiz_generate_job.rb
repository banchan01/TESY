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
      You are an expert at dialogue analysis. You need to infer the **preceding statement** in a conversation.
      
      Roles:
      - **Speaker A** (You): Said something first.
      - **Speaker B** (User): Replied to Speaker A.

      Task: 
      Given Speaker B's reply, infer the most likely and natural sentence Speaker A said just before.
      
      Guidelines:
      1. **Causality**: Analyze Speaker B's emotion, tone, and information. What kind of question or statement from Speaker A would lead to this specific reply?
      2. **Diverse Scenarios**: Speaker B's reply could be an answer to a question, a reaction to a story, a disagreement, or a simple greeting.
      3. **Strict Prohibition**: NEVER repeat or paraphrase Speaker B's sentence.
      4. **Naturalness**: The inferred sentence should sound like something a native speaker would say in a real conversation.

      Output Format (JSON):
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
