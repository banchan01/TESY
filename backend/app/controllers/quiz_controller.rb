class QuizController < ApplicationController
  # 해당 유저의 문제들 로드 api
  def quiz_list_req
    @user = User.find_by(username: params[:username])
    
    if @user
      reviews = QuizContent.where(user_id: @user.id)
                             .select(:id, :context_message, :category, :created_at)
      render json: { success: true, reviews: reviews }
    else
      render json: { success: false, message: '유저를 찾지 못했습니다.' }, status: :not_found
    end
  end
  
  # 해당 문제의 세부사항 로드 api
  def quiz_detail_req
    review = QuizContent.select(:original_text, :corrected_text, :context_message, :category, :quiz_text, :quiz_answer, :answer_translation, :explanation)
                          .find_by(id: params[:id])
    
    if review
      render json: { success: true, review: review }
    else
      render json: { success: false, message: '해당하는 문제를 찾지 못했습니다.' }, status: :not_found
    end
  end
end