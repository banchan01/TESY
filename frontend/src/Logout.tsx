import { useDispatch } from 'react-redux';
import { logoutUser } from './store/userSlice';

const useLogout = () => {
    const dispatch = useDispatch();

    const handleLogout = async () => {
        try {
            const response = await fetch('http://localhost:3000/logout', {
                method: 'DELETE',
                credentials: 'include',
            });
            const data = await response.json();

            if (response.ok) {
                dispatch(logoutUser());
                alert(data.message || "로그아웃 되었습니다.");
            } else {
                alert(data.error || "로그아웃 실패");
            }
        } catch (error) {
            console.error("로그아웃 에러", error);
            alert("로그아웃 중 오류가 발생했습니다.");
        }
    };

    return handleLogout;
};

export default useLogout;