import React, { useEffect, useState, useRef } from 'react';
import styles from './QuizChat.module.css';

interface QuizChatProps {
    quizId: number;
}

interface QuizDetail {
  original_text: string;
  corrected_text: string;
  context_message: string;
  category: string;
  quiz_text: string;
  quiz_answer: string[];
  answer_translation: string;
  explanation: string;
}

const QuizChat: React.FC<QuizChatProps> = ({ quizId }) => {
  // db에서 가져온 문제 상세정보
  const [detail, setDetail] = useState<QuizDetail | null>(null);
  // 사용자 입력
  const [userAnswer, setUserAnswer] = useState("");
  // 사용자 입력 답 순서대로 저장
  const [filledAnswers, setFilledAnswers] = useState<string[]>([]);
  // 답안 현재 idx
  const [currentBlankIndex, setCurrentBlankIndex] = useState(0);
  // 답변 날아가는 중 표시
  const [isFlying, setIsFlying] = useState(false);
  // 퀴즈 완료 여부
  const [isComplete, setIsComplete] = useState(false);
  // 정답 말풍선 표시 여부
  const [showCorrected, setShowCorrected] = useState(false);
  // 오답 메시지
  const [wrongMessage, setWrongMessage] = useState<string | null>(null);
  // 정답 보기 버튼 표시
  const [showAnswerButton, setShowAnswerButton] = useState(false);
  // 입력창 포커스용
  const inputRef = useRef<HTMLInputElement>(null);

  // 입력창 자동 포커스 로직
  useEffect(() => {
    if (!isFlying && !isComplete && detail) {
      inputRef.current?.focus();
    }
  }, [isFlying, isComplete, detail, currentBlankIndex]);

  useEffect(() => {
    const fetchDetail = async () => {
      setDetail(null);
      setUserAnswer("");
      setFilledAnswers([]);
      setCurrentBlankIndex(0);
      setIsFlying(false);
      setIsComplete(false);
      setShowCorrected(false);
      
      try {
        const response = await fetch(`http://localhost:3000/quiz_detail?id=${quizId}`);
        if(response.ok) {
          const data = await response.json();
          if(data.success) {
            setDetail(data.review);
          }
        }
      } finally {
        // detail이 null이 아니게 될 때 useEffect에서 포커스하게 됨
      }
    };
    
    if(quizId) fetchDetail();
  }, [quizId]);

  const handleSubmit = () => {
    if(!detail || !userAnswer.trim() || isFlying || isComplete) return;
    
    const trimmedAnswer = userAnswer.trim();
    const correctAnswer = detail.quiz_answer[currentBlankIndex];
    
    // 날아가는 애니메이션
    setIsFlying(true);
    setWrongMessage(null);
    
    setTimeout(() => {
      // 정답 체크
      const isCorrect = trimmedAnswer.toLowerCase() === correctAnswer.toLowerCase();
      
      if (!isCorrect) {
        // 오답 처리
        setIsFlying(false);
        setUserAnswer("");
        setWrongMessage(`❌ Wrong! Try again.`);
        setShowAnswerButton(true); // 정답 보기 버튼 표시
        return;
      }
      
      // 정답이면 저장
      const newFilledAnswers = [...filledAnswers, trimmedAnswer];
      setFilledAnswers(newFilledAnswers);
      setUserAnswer("");
      // 애니메이션 끝내기
      setIsFlying(false);
      setWrongMessage(null);
      
      // 실제 텍스트 내의 빈칸 개수 계산
      const totalBlanks = (detail.quiz_text.match(/____+/g) || []).length;
      
      // 모든 빈칸이 채워졌는지 검사
      if (currentBlankIndex + 1 >= totalBlanks) {
        setIsComplete(true);
        setTimeout(() => setShowCorrected(true), 500);
      } else {
        setCurrentBlankIndex(currentBlankIndex + 1);
      }
    }, 600);
  };

  // 정답 보기
  const handleShowAnswer = () => {
    if (!detail) return;
    setFilledAnswers(detail.quiz_answer);
    setCurrentBlankIndex(detail.quiz_answer.length);
    setIsComplete(true);
    setShowAnswerButton(false);
    setWrongMessage(null);
    setTimeout(() => setShowCorrected(true), 500);
  };

  // 퀴즈 정답 채워 보여주는 함수
  const renderQuizText = () => {
    if (!detail) return null;
    
    let text = detail.quiz_text;
    let blankCount = 0;
    
    return text.split(/(____+)/).map((part, idx) => {
      if (part.match(/^____+$/)) {
        const answer = filledAnswers[blankCount];
        const isCurrentBlank = blankCount === currentBlankIndex;
        blankCount++;
        
        return (
          <React.Fragment key={idx}>
            [
            <span 
              className={`${styles.blank} ${answer ? styles.filled : ''} ${isCurrentBlank ? styles.currentBlank : ''}`}
            >
              {answer || '\u00A0'}
            </span>
            ]
          </React.Fragment>
        );
      }
      return <span key={idx}>{part}</span>;
    });
  };

  if (!detail) return null;

  return (  
    <div className={styles.container}>
      <div className={styles.messageArea}>
        
        {/* 상대 메세지 */}
        <div className={styles.contextMsg}>
          <div className={styles.contextLabel}>TESY</div>
          {detail.context_message}
        </div>

        {/* 사용자의 원래 메세지 */}
        <div className={`${styles.userMsg} ${isComplete ? styles.fadingOut : ''}`}>
           <div className={styles.userLabel}>Your Sentence</div>
          {detail.original_text}
        </div>

        {/* 고쳐진 메세지 */}
        {showCorrected && (
          <div className={`${styles.correctedMsg} ${styles.fadeIn}`}>
            <div className={styles.correctedLabel}>✓ Corrected</div>
            <div className={styles.correctedText}>{detail.corrected_text}</div>
          </div>
        )}

        {/* 퀴즈 */}
        {!isComplete && (
          <div className={styles.quizMsg}>
             <div className={styles.quizLabel}>Fill in the blanks!</div>
            <div className={styles.quizText}>
              {renderQuizText()}
            </div>
            {detail.answer_translation && (
              <div className={styles.quizTranslation}>
                {detail.answer_translation}
              </div>
            )}
          </div>
        )}

        {/* AI 설명 (학습 가이드) - 퀴즈 완료 후 표시 */}
        {isComplete && detail.explanation && (
          <div className={`${styles.explanationMsg} ${styles.fadeIn}`}>
            <div className={styles.explanationLabel}>💡 Tutor's Note</div>
            <div className={styles.explanationText}>
              {detail.explanation}
            </div>
          </div>
        )}
      </div>

      {/* 오답 메시지, 정답 보기 버튼 */}
      {wrongMessage && (
        <div className={styles.wrongMessageArea}>
          <span className={styles.wrongMessage}>{wrongMessage}</span>
          {showAnswerButton && (
            <button onClick={handleShowAnswer} className={styles.showAnswerBtn}>
              💡 Show Answer
            </button>
          )}
        </div>
      )}

      {/* 입력창 */}
      <div className={styles.inputArea}>
        <input 
          ref={inputRef}
          type="text" 
          value={userAnswer}
          onChange={(e) => setUserAnswer(e.target.value)}
          placeholder={"Fill in the blank in sequence"}
          onKeyDown={(e) => e.key === 'Enter' && handleSubmit()}
          className={styles.input}
          disabled={isFlying}
        />
        <button 
          onClick={handleSubmit}
          className={`${styles.sendBtn} ${isFlying ? styles.flying : ''}`}
          disabled={isFlying || !userAnswer.trim()}
        >
          {isFlying ? '✈️' : 'Send'}
        </button>
        
        {isFlying && (
          <div className={styles.flyingWord}>
            {userAnswer}
          </div>
        )}
      </div>
    </div>
  );
};

export default QuizChat;