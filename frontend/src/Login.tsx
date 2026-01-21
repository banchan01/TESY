import { useState } from 'react';
import { useDispatch } from 'react-redux';
import { loginUser } from './store/userSlice';

import styles from './Login.module.css';

interface LoginProps {
  offModal: () => void;
}

function Login({ offModal }: LoginProps) {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const dispatch = useDispatch();

  const handleLogin = async () => {
    try {
      const response = await fetch('http://localhost:3000/login', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include', // 세션 쿠키 주고받기 위해 필수
        body: JSON.stringify({ username, password }),
      });

      const data = await response.json();

      if (response.ok) {
        dispatch(loginUser({ username: data.user, telegram_username: data.telegram_username }));
        alert("로그인 성공!");
        setUsername("");
        setPassword("");
        offModal();
      } else {
        alert(data.error || "로그인 실패");
      }
    } catch (error) {
      console.error("Login Error:", error);
      alert("서버 통신 에러");
    }
  };

  return (
    <div className={styles.container}>
      <h2>Welcome Back</h2>
      <div className={styles.formGroup}>
        <input 
          className={styles.input}
          placeholder="Username" 
          value={username} 
          onChange={(e) => setUsername(e.target.value)} 
        />
        <input 
          className={styles.input}
          type="password" 
          placeholder="Password" 
          value={password} 
          onChange={(e) => setPassword(e.target.value)} 
        />
      </div>
      <button className={styles.submitBtn} onClick={handleLogin}>Sign In</button>
    </div>
  );
}

export default Login;
