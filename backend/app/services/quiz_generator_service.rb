class QuizGeneratorService
  def self.call(original, corrected)
    new(original, corrected).execute
  end
  
  # 생성자
  def initialize(original, corrected)
    @source = original.split
    @target = corrected.split
    @rows = @source.size
    @cols = @target.size
  end

  def execute
    matrix = calculate_matrix
    edits = backtrack(matrix)
    generate_quiz(edits)
  end

  private

  # 레벤슈타인 거리 알고리즘 matrix 채우기
  def calculate_matrix
    matrix = Array.new(@rows + 1) { Array.new(@cols + 1) }
    (0..@rows).each { |i| matrix[i][0] = i }
    (0..@cols).each { |j| matrix[0][j] = j }

    (1..@rows).each do |i|
      (1..@cols).each do |j|
        if @source[i - 1].downcase == @target[j - 1].downcase
          matrix[i][j] = matrix[i - 1][j - 1]
        else
          matrix[i][j] = [
            matrix[i - 1][j] + 1,    # 삭제
            matrix[i][j - 1] + 1,    # 삽입
            matrix[i - 1][j - 1] + 1 # 수정
          ].min
        end
      end
    end
    matrix
  end

  # 각 단어 keep / substituted / deleted / inserted 상태 파악
  def backtrack(matrix)
    edits = []
    i, j = @rows, @cols

    while i > 0 || j > 0
      # 같은 단어 or 대체
      if i>0 && j>0 && (@source[i-1].downcase == @target[j-1].downcase || matrix[i][j]==matrix[i-1][j-1]+1)
        type = (@source[i-1].downcase==@target[j-1].downcase ? :keep : :substituted)
        edits << {type: type, word: @target[j-1]}
        i-=1
        j-=1
      
      # 삭제 
      elsif i>0 && (j==0 ||matrix[i][j]==matrix[i-1][j]+1)
        edits << {type: :deleted, word: nil}
        i-=1

      # 삽입
      else
        edits << {type: :inserted, word: @target[j - 1]}
        j-=1
      end
    end
    # 마지막 뒤집기
    edits.reverse
  end

  # 빈칸 포함된 퀴즈 문장 and 빈칸 정답 생성 함수
  def generate_quiz(edits)
    # 최종 퀴즈 문장 리스트
    quiz_parts = []
    # 빈칸 정답 리스트
    answers = []
    # 틀린 단어 연속되는지 확인하기 위해
    current_blank = []

    edits.each do |edit|
      if edit[:type] == :keep
        # 이전에 쌓인 변경사항이 있으면 빈칸으로 처리
        if current_blank.any?
          quiz_parts << "[____]"
          answers << current_blank.join(" ")
          current_blank = []
        end
        quiz_parts << edit[:word]
      else
        # 바뀐 단어나 추가된 단어는 빈칸 정답 후보로 수집
        current_blank << edit[:word] if edit[:word]
      end
    end

    # 문장 끝이 빈칸인 경우
    if current_blank.any?
      quiz_parts << "[____]"
      answers << current_blank.join(" ")
    end

    {
      quiz_text: quiz_parts.join(" "),
      answers: answers
    }
  end
end