import { useState, useEffect } from 'react';
import { useSelector, useDispatch } from 'react-redux';
import type { RootState } from './store';
import { loginUser } from './store/userSlice';
import Register from './Register.tsx';
import Login from './Login.tsx';
import Header from './components/Header';
import Modal from './components/Modal';
import useLogout from './Logout';
import Home from './Home.tsx';
import Quiz_page from './Quiz_page.tsx';

import styles from './App.module.css';

function App() {
  // user라는 데이터 속에서 username, telegram_username 값 들고와서 저장.
  const { username, telegram_username } = useSelector((state: RootState) => state.user);
  const dispatch = useDispatch();
  const handleLogout = useLogout();

  // useState는 컴포넌트에서 유지되어야 할 메모리를 할당 받는 함수. isLoginOpen, setIsLoginOpen을 위한 메모리 할당
  const [isLoginOpen, setIsLoginOpen] = useState(false);
  const [isRegisterOpen, setIsRegisterOpen] = useState(false);
  const [currentPage, setCurrentPage] = useState<'home'|'quiz'>(() => {
    return (localStorage.getItem('currentPage') as 'home'|'quiz') || 'home';
  });

  useEffect(() => {
    localStorage.setItem('currentPage', currentPage);
  }, [currentPage]);


  const isLoggedIn = !!username;

  // dispatch에 변화가 있을때 checkLoginStatus 함수가 실행된다. 하지만 dispatch는 변하지 않으므로, F5 또는 처음 로딩될때 실행되는 함수이다.
  // 로그인 여부 체크 요청
  useEffect(() => {
    const checkLoginStatus = async() => {
      try {
        const response = await fetch('http://localhost:3000/me', {
          credentials: 'include'
        });
        if(response.ok) {
          const data = await response.json();
          dispatch(loginUser({username: data.username, telegram_username: data.telegram_username}));
        }
      } catch(error) {
        console.error('로그인 여부 체크 실패',error);
      }
    };
    checkLoginStatus();
  }, [dispatch]);

  return (
    <>
      <Header 
        isLoggedIn={isLoggedIn}
        username={username}
        telegram_username={telegram_username}
        onLoginClick={() => setIsLoginOpen(true)}
        onRegisterClick={() => setIsRegisterOpen(true)}
        onLogoutClick={handleLogout}
        onHomeClick={()=>setCurrentPage('home')}
      />
      
      <main className={styles.main}>
         {isLoggedIn&&currentPage==='quiz' ? (
          <Quiz_page/>
         ) : (
          <Home onStartClick={()=>isLoggedIn ? setCurrentPage('quiz') : alert("Please login to access service.") }/>
         )} 
      </main>

      {/* 로그인 모달 */}
      <Modal isOpen={isLoginOpen} onClose={() => setIsLoginOpen(false)}>
        <Login offModal={() => setIsLoginOpen(false)} />
      </Modal>

      {/* 회원가입 모달 */}
      <Modal isOpen={isRegisterOpen} onClose={() => setIsRegisterOpen(false)}>
        <Register offModal={() => setIsRegisterOpen(false)} />
      </Modal>
    </>
  );
}

export default App;