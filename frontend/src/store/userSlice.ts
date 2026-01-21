import { createSlice } from '@reduxjs/toolkit';
import type {PayloadAction} from '@reduxjs/toolkit';

// 1. 저장할 데이터의 타입
interface UserState {
  username: string;
  telegram_username: string;
}

// 2. 초기값 
const initialState: UserState = {
  username: "",
  telegram_username: ""
};

export const userSlice = createSlice({
  name: 'user',
  initialState,
  reducers: {
    // 3. 회원가입 성공 시 데이터를 채우는 로직
    registerUser: (state, action: PayloadAction<UserState>) => {
      state.username = action.payload.username;
      state.telegram_username = action.payload.telegram_username;
    },
    // 4. 로그인 성공 시 데이터 채우기
    loginUser: (state, action: PayloadAction<{ username: string; telegram_username: string }>) => {
      state.username = action.payload.username;
      state.telegram_username = action.payload.telegram_username;
    },
    // 5. 로그아웃
    logoutUser: (state) => {
      state.username = "";
      state.telegram_username = "";
    },
  },
});

export const { registerUser, loginUser, logoutUser } = userSlice.actions;
// createSlice 함수의 return 중에 reducer라는 속성이 있음.
export default userSlice.reducer;