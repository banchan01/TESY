import React from 'react';

import styles from './Home.module.css';

interface HomeProps {
  onStartClick: () => void;
}

const Home: React.FC<HomeProps> = ({ onStartClick }) => {
  return (
    <div className={styles.container}>
      <div className={styles.hero}>
        <h1 className={styles.title}>
          Welcome to <span className={styles.highlight}>TESY</span>
        </h1>
        <p className={styles.subtitle}>
          AI English learning chat service
        </p>
        <button className={styles.startBtn} onClick={onStartClick}>
          ✨ Start Learning!
        </button>
      </div>

      <div className={styles.telegramConnection}>
        <div className={styles.stepCard}>
          <div className={styles.stepIcon}>🙌</div>
          <div className={styles.stepContent}>
            <h3>Register</h3>
            <p>Send <strong>code</strong> to Bot to verify your account</p>
          </div>
        </div>

        <div className={styles.arrow}>→</div>

        <div className={styles.stepCard}>
          <div className={styles.stepIcon}>💬</div>
          <div className={styles.stepContent}>
            <h3>Chat</h3>
            <p>Use <strong>TESY</strong> on Telegram when chatting with friends</p>
          </div>
        </div>

        <div className={styles.arrow}>→</div>

        <div className={styles.stepCard}>
          <div className={styles.stepIcon}>🧠</div>
          <div className={styles.stepContent}>
            <h3>Quiz</h3>
            <p>Take quizzes on <strong style={{color: 'var(--primary-color)'}}>TESY</strong> website</p>
          </div>
        </div>
      </div>

      <a 
        href="https://t.me/TESY2_bot" 
        target="_blank" 
        rel="noopener noreferrer"
        className={styles.telegramBtn}
      >
        <span className={styles.tgIcon}>✈️</span>
        Open Telegram Bot
      </a>
    </div>
  );
};

export default Home;
