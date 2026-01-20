import { configureStore } from '@reduxjs/toolkit';
import userReducer from './userSlice';

export const store = configureStore({
  reducer: {
    user: userReducer,
  },
});

// store.getState 하면 reducer 의 {} 내부에 있는 것들이 튀어나옴.
export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;