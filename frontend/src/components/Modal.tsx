import React from 'react';

import styles from './Modal.module.css';

// children은 모달에 넣을 컴포넌트
interface ModalProps {
  isOpen: boolean;
  onClose: () => void;
  children: React.ReactNode;
}

const Modal: React.FC<ModalProps> = ({ isOpen, onClose, children }) => {
  if (!isOpen) return null;

  return (
    <div className={styles.overlay}>
      <div className={styles.content}>
        <button 
          onClick={onClose}
          className={styles.closeButton}
        >
          X
        </button>
        {children}
      </div>
    </div>
  );
};

export default Modal;
