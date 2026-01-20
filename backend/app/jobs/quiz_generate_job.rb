class QuizGenerateJob < ApplicationJob
  queue_as :default

  def perform(review_content_id)
    # db에서 객체 가져옴
    review = ReviewContent.find_by(id: review_content_id)
    return unless review

    # 문맥 추론 (이전 대화 예측)
    puts "문맥 분석 시작"
    context_result = ask_gpt_context(review.original_text)
    
    # 카테고리 분석 (Grammar, Vocabulary, Nuance)
    puts "카테고리 분석 시작"
    category_result = ask_gpt_category(review.original_text, review.corrected_text)

    # 퀴즈 생성
    puts "퀴즈 생성 시작"
    quiz_result = QuizGeneratorService.call(review.original_text, review.corrected_text)

    # 결과 업데이트
    review.update(
      context_message: context_result,
      category: category_result,
      quiz_text: quiz_result[:quiz_text],
      quiz_answer: quiz_result[:answers]
    )
    
    puts "분석 완료 - 문맥: #{context_result} / 카테고리: #{category_result} / 퀴즈문장 : #{quiz_result[:quiz_text]} / 퀴즈정답 : #{quiz_result[:answers]}"
  end

  private

  def ask_gpt_context(text)
    api_key = ENV["GPT_KEY"]
    response = HTTParty.post("https://api.openai.com/v1/chat/completions",
        headers: {
            "Content-Type" => "application/json",
            "Authorization" => "Bearer #{api_key}"
        },
        body: {
            model: "gpt-5-nano",
            messages: [
                { role: "system", content: "You are a context generator for an English learning app. Analyze the tone, nuance, and content of the user's provided sentence. Infer a naturally preceding statement from a conversation partner that would have led to this user's sentence. Return ONLY the inferred preceding sentence in English. Do not include any explanations, labels, or additional text." },
                { role: "user", content: text }
            ]
            }.to_json
    )

    response.dig("choices", 0, "message", "content") || "문맥 파악 실패"
  end

  def ask_gpt_category(original, corrected)
    api_key = ENV["GPT_KEY"]
    response = HTTParty.post("https://api.openai.com/v1/chat/completions",
        headers: {
            "Content-Type" => "application/json",
            "Authorization" => "Bearer #{api_key}"
        },
        body: {
            model: "gpt-5-nano",
            messages: [
                { role: "system", content: "Compare the original and corrected sentences. Classify the error into ONE of these categories: 'Grammar', 'Vocabulary', 'Nuance'. Only output the category name." },
                { role: "user", content: "Original: #{original}\nCorrected: #{corrected}" }
            ]
            }.to_json
    )

    response.dig("choices", 0, "message", "content")&.strip || "Grammar"
  end

  
end
