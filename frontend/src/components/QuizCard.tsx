import React from 'react';

import styles from './QuizCard.module.css';

export interface QuizItem {
  id: number;
  context_message: string;
  category: string;
  created_at: string;
}

interface QuizCardProps {
  quiz: QuizItem;
  isSelected: boolean;
  onClick: () => void;
}

const QuizCard: React.FC<QuizCardProps> = ({ quiz, isSelected, onClick }) => {
  return (
    <div 
      onClick={onClick}
      className={`${styles.card} ${isSelected ? styles.selected : ''}`}
    >
      <div className={styles.category}>{quiz.category}</div>
      <div className={styles.context}>
        {quiz.context_message}
      </div>
      <div className={styles.date}>
        {new Date(quiz.created_at).toLocaleDateString()}
      </div>
    </div>
  );
};

export default QuizCard;
