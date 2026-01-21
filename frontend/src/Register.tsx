import { useState, useEffect } from 'react';
import styles from './Register.module.css';

interface RegisterProps {
  offModal: () => void;
}

function Register({ offModal }: RegisterProps) {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [password_confirmation, recheckPassword] = useState("");
  const [telegram_username, setTelegram_username] = useState("");
  const [errors, setErrors] = useState<{ [key: string]: string[] }>({});
  const [authCode, setAuthCode] = useState("");
  const [isVerified, setIsVerified] = useState(false);
  

  useEffect(() => {
    let interval: number;

    if (authCode && !isVerified) {
      interval = window.setInterval(async () => {
        try {
          const response = await fetch(`http://localhost:3000/registration/status?username=${username}`);
          const data = await response.json();
          if (data.is_verified) {
            setIsVerified(true);
            clearInterval(interval);
          }
        } catch (error) {
          console.error("Verification check failed", error);
        }
      }, 3000);
    }

    return () => {
      if (interval) clearInterval(interval);
    };
  }, [authCode, isVerified, username]);

  const auth_code_req = async () => {
    // 요청 전에 이전 에러 메시지 초기화
    setErrors({});
    setAuthCode(""); // 요청 시 이전 인증코드 초기화
    setIsVerified(false);
    try {
      const response = await fetch('http://localhost:3000/registration/initiate', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          user: { username, password, password_confirmation, telegram_username }
        }),
      });

      const data = await response.json();

      if (response.ok) {
        setAuthCode(data.auth_code); // 서버로부터 받은 인증코드를 상태에 저장
        alert(`Please send the code below to @TESY2_bot.`);
      } else {
        // 문자열 배열로 에러를 상태에 저장합니다.
        if (data.errors) {
            const newErrors: { [key: string]: string[] } = {};
            data.errors.forEach((error: string) => {
                if (error.toLowerCase().includes('telegram')) {
                    newErrors.telegram_username = [...(newErrors.telegram_username || []), error];
                } else if (error.toLowerCase().includes('username')) {
                    newErrors.username = [...(newErrors.username || []), error];
                } else if (error.toLowerCase().includes('password confirmation')) {
                    newErrors.password_confirmation = [...(newErrors.password_confirmation || []), error];
                } else if (error.toLowerCase().includes('password')) {
                    newErrors.password = [...(newErrors.password || []), error];
                } else {
                    newErrors.base = [...(newErrors.base || []), error];
                }
            });
            setErrors(newErrors);
        }
        alert(`입력 내용을 확인해주세요.`);
      }
    } catch (error) {
      console.error("통신 에러:", error);
      alert("서버와 연결할 수 없습니다.");
    }
  };

  const register_req = async () => {
    try {
      const response = await fetch('http://localhost:3000/signup',{
        method: 'POST',
        headers: {
          'Content-Type' : 'application/json'
        },
        body: JSON.stringify({user:{username}})
      });

      const data = await response.json();

      if(response.ok) {
        alert(data.message)
        offModal();
      } else {
        alert(data.error)
      }
    } catch(error) {
      console.error("회원가입 오류",error);
      alert("회원가입 중 오류가 발생했습니다.")
    }
  }
  return (
    <div className={styles.container}>
      <h2>Create Account</h2>
      {errors.base && <div className={styles.baseError}>{errors.base.join(', ')}</div>}
      
      <div className={styles.inputGroup}>
        <input className={styles.input} placeholder="Username" onChange={(e) => setUsername(e.target.value)} />
        {errors.username && <div className={styles.error}>{errors.username.join(', ')}</div>}
        
        <input className={styles.input} type="password" placeholder="Password" onChange={(e) => setPassword(e.target.value)} />
        {errors.password && <div className={styles.error}>{errors.password.join(', ')}</div>}
        
        <input className={styles.input} type="password" placeholder="Confirm Password" onChange={(e) => recheckPassword(e.target.value)} />
        {errors.password_confirmation && <div className={styles.error}>{errors.password_confirmation.join(', ')}</div>}
        
        <input className={styles.input} placeholder="Telegram ID (without @)" onChange={(e) => setTelegram_username(e.target.value)} />
        {errors.telegram_username && <div className={styles.error}>{errors.telegram_username.join(', ')}</div>}
      </div>

      <button className={styles.authReqBtn} onClick={auth_code_req}>Request Auth Code</button>

      {authCode && (
        <div className={styles.authCodeBox}>
          <p>Send this message to our <a href="https://t.me/TESY2_bot" target="_blank" rel="noopener noreferrer" style={{color: '#229ED9', textDecoration: 'underline'}}>Telegram Bot</a></p>
          <strong className={styles.authCode}>/code {authCode}</strong>
        </div>
      )}

      <button 
        onClick={register_req} 
        disabled={!isVerified} 
        className={`${styles.submitBtn} ${isVerified ? styles.active : styles.inactive}`}
      >
          {isVerified ? "Complete Registration" : "Waiting for Verification..."}
      </button>
    </div>
  );
}

export default Register;