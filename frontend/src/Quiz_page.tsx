import { useState, useEffect } from 'react';
import { useSelector } from 'react-redux';
import type { RootState } from './store';

import QuizCard, { type QuizItem } from './components/QuizCard';
import QuizChat from './components/QuizChat';

import styles from './Quiz_page.module.css';

function Quiz_page() {
  const { username } = useSelector((state: RootState) => state.user);
  const [quizList, setQuizList] = useState<QuizItem[]>([]);
  const [selectedQuizId,setSelectedQuizId] = useState<number | null>(null);

  useEffect(() => {
    const fetchQuizList = async()=>{
      if (!username) return;
      try {
        const response = await fetch(`http://localhost:3000/quiz_list?username=${username}`)
        if(response.ok) {
          const data = await response.json()
          if (data.success) {
            setQuizList(data.reviews || []);
          }
        }
      } catch(error) {
        console.log('Failed to fetch quiz list', error);
      }
    }; fetchQuizList();

  }, [username]);
  
  return (
    <div className={styles.container}>
      {/* 왼쪽 목록 영역 */}
      <div className={styles.sidebar}>
        <h2>Quiz List</h2>
        <div className={styles.listContainer}>
          {/* quizList 배열에서 하나씩 꺼내서 QuizeCard 적용 */}
          {quizList.map((quiz) => (
            <QuizCard 
              key={quiz.id}
              quiz={quiz}
              isSelected={selectedQuizId === quiz.id}
              onClick={() => setSelectedQuizId(quiz.id)}
            />
          ))}
        </div>
      </div>

      {/* 오른쪽 상세 내용 영역 */}
      <div className={styles.contentArea}>
        {selectedQuizId ? (
          <QuizChat quizId ={selectedQuizId}/>
        ) : (
          <div className={styles.placeholder}>
            <p>Select a chat from the list to start!</p>
          </div>
        )}
      </div>
    </div>
  );
}

export default Quiz_page;
