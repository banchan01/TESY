# TESY

`TESY` is an AI English chatting assistant built to help users express themselves more clearly on Telegram when English expressions don’t come to mind.  
Instead of repeatedly checking translators or LLMs, `TESY` provides natural expression suggestions directly within Telegram, along with a web service for reviewing and learning from past mistakes.

---

### 🧩 Telegram Bot Example
Users can ask TESY to improve unclear English expressions directly in Telegram.

<img width="754" height="349" alt="Telegram Bot Example" src="https://github.com/user-attachments/assets/d5d90480-bcd0-4706-949e-cfe5ff254d57" />

---

### 🎯 Quiz Example
TESY turns corrected sentences into fill-in-the-blank quizzes so users can actively learn from their mistakes.

<img width="715" height="656" alt="Quiz Example" src="https://github.com/user-attachments/assets/b3aabdea-9720-4428-98d7-387a0eb86b2a" />

---

## Features

TESY consists of two main components.

### 1.🤖Telegram Bot

**1-1. Getting Started**  
- Users can start the bot with the `/start` command to view basic usage instructions.
예시
<img width="749" height="473" alt="image" src="https://github.com/user-attachments/assets/968b5ff9-16b0-4314-aeca-09797befdc51" />

**1-2. Signup Verification**  
- During signup, users receive a verification code via the bot.  
- The signup button is activated once the verification is completed.
예시 사진


**1-3. Expression Correction**  
- Users can mention `@TESY2_bot` with an unclear English sentence and use `/help` to request a correction.  
- TESY suggests a more natural expression, which can be sent directly to the chat by tapping the popup.

---

### 2.🕸️Website

**2-1. Quiz-Based Learning**  
- TESY provides fill-in-the-blank quizzes based on corrected sentences from the Telegram bot.  
- This allows users to actively review and learn from their past mistakes.


## Architecture 
그림 넣을거임..

## Installation 
This project can be set up either **Locally** (for development) or using **Docker** (for testing/deployment).

## 🏗️ Prerequisites
- **Ruby**: `3.4.x`
- **Node.js**: `20.x` or higher
- **PostgreSQL**: `16` or higher (Running on port `5432`)

---

## ⚙️ 1. Environment Setup
Create a [.env](cci:7://file:///c:/Users/kimmc/Desktop/project/TESY/.env:0:0-0:0) file in the root directory and fill in your credentials.
> [!IMPORTANT]
> To avoid environment conflicts, always use `127.0.0.1` for local setup.

```properties
# Database (Local Postgres)
DATABASE_HOST=127.0.0.1
DATABASE_USERNAME=postgres  # Your local postgres username
DATABASE_PASSWORD=your_password

# API Keys
TELEGRAM_BOT_TOKEN=your_token
GPT_KEY=your_key
GEMINI_KEY=your_key
## Documentation 
api 문서

## License
mit로
