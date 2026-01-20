import styles from './Home.module.css';

interface HomeProps {
  onStartClick?: () => void;
}

export default function Home({ onStartClick }: HomeProps) {
  return (
    <div className={styles.container}>
      <div className={styles.hero}>
        <h1>Welcome to TESY</h1>
        <p className={styles.subtitle}>Your AI-powered English learning companion</p>
        
        {onStartClick && (
          <button 
            onClick={onStartClick}
            className={styles.startBtn}
          >
            ✨ Start Learning
          </button>
        )}
      </div>

      <div className={styles.features}>
        <div className={styles.featureCard}>
          <div className={styles.iconWrapper}>
            <span className={styles.icon}>💬</span>
          </div>
          <h3>Interactive Quizzes</h3>
          <p>Practice English with contextual quizzes based on real conversations</p>
        </div>

        <div className={styles.featureCard}>
          <div className={styles.iconWrapper}>
            <span className={styles.icon}>🎯</span>
          </div>
          <h3>Personalized Learning</h3>
          <p>Track your progress and get tailored feedback on your English usage</p>
        </div>

        <div className={styles.featureCard}>
          <div className={styles.iconWrapper}>
            <span className={styles.icon}>⚡</span>
          </div>
          <h3>Instant Feedback</h3>
          <p>Get immediate corrections and explanations to improve faster</p>
        </div>
      </div>
    </div>
  );
}
