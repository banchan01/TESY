import React from 'react';

import styles from './Header.module.css';

interface HeaderProps {
  isLoggedIn: boolean;
  username: string;
  telegram_username: string;
  onLoginClick: () => void;
  onRegisterClick: () => void;
  onLogoutClick: () => void;
  onHomeClick: () => void;
}

// Header는 리액트 컴포넌트 이다.
const Header: React.FC<HeaderProps> = ({ isLoggedIn, username, telegram_username, onLoginClick, onRegisterClick, onLogoutClick, onHomeClick }) => {
  return (
    <header className={styles.header}>
      
      <div onClick={onHomeClick} className={styles.logo}>TESY</div>
      
      <div>
        {isLoggedIn ? (
          <div className={styles.userInfo}>
            <span>Welcome <strong>{telegram_username ? `@${telegram_username}` : username}</strong></span>
            <button onClick={onLogoutClick}>Logout</button>
          </div>
        ) : (
          <div className={styles.navButtons}>
            <button onClick={onLoginClick}>Sign In</button>
            <button onClick={onRegisterClick}>Sign Up</button>
          </div>
        )}
      </div>
    </header>
  );
};

export default Header;
