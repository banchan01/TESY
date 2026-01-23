# TESY

`TESY` is an AI English chatting assistant built to help users express themselves more clearly on Telegram when English expressions don’t come to mind.  
Instead of repeatedly checking **translators** or **LLMs**, `TESY` provides natural expression suggestions directly within [Telegram](https://t.me/TESY2_bot), along with a [web service](https://tesybot.site/) for reviewing and learning from past mistakes.

### 🧩 Telegram Bot Example
Users can ask TESY to improve unclear English expressions directly in Telegram.<br>
<br>
<a id="telegram-bot-example"></a>
<img width="754" height="349" alt="Telegram Bot Example" src="https://github.com/user-attachments/assets/d5d90480-bcd0-4706-949e-cfe5ff254d57" />

---

### 🎯 Quiz Example
TESY turns corrected sentences into fill-in-the-blank quizzes so users can actively learn from their mistakes.<br>
<br>
<a id="quiz-example"></a>
<img width="715" height="656" alt="Quiz Example" src="https://github.com/user-attachments/assets/b3aabdea-9720-4428-98d7-387a0eb86b2a" />

---

# Features

TESY consists of two main features.

### 🤖 Telegram Bot

**1-1. Getting Started**  
- Users can start the bot with the `/start` command to view basic usage instructions.<br>
<br>
<img width="749" height="473" alt="image" src="https://github.com/user-attachments/assets/968b5ff9-16b0-4314-aeca-09797befdc51" /><br>
<br>

**1-2. Signup Verification**  
- During signup, users receive a verification code via the bot.  
- The signup button is activated once the verification is completed.<br>

| Before Signup | After Signup |
|---------------|--------------|
| <img width="435" alt="회원가입전" src="https://github.com/user-attachments/assets/c47c5389-6f84-48d3-a586-8989970eca0e" /> | <img width="432" alt="회원가입후" src="https://github.com/user-attachments/assets/0cb0ba9f-57d4-4857-ad61-4587b86c8bb4" /> |

<br>

**1-3. Expression Correction**  
- Users can mention `@TESY2_bot` with an unclear English sentence and use `/help` to request a correction.  
- TESY suggests a more natural expression, which can be sent directly to the chat by tapping the popup.  
- 👉 See the example here: [Telegram Bot Example](#-telegram-bot-example)


---

### 🕸️ Website

**2-1. Quiz-Based Learning**  
- TESY provides fill-in-the-blank quizzes based on corrected sentences from the Telegram bot.  
- This allows users to actively review and learn from their past mistakes.
- 👉 See the example here: [Quiz Example](#-quiz-example)

---
# Architecture 

<img width="2202" height="728" alt="아키텍쳐" src="https://github.com/user-attachments/assets/f854d30a-5f75-4a87-8b81-be75ed462e70" />

- The service is deployed on a single `AWS EC2` instance including `docker containers`.
- `Nginx` runs inside the frontend container and serves as the unified entry point for all external traffic.
  -  `/` → Serves the React SPA (static files)
  -  `/api` → Proxies requests to the Rails backend container
- All external traffic enters the system via **HTTPS**, with HTTP automatically redirected to HTTPS.
---
# Installation 

## ⚙️ Environment Setup

Create a `.env` file in the project root and configure the following variables:

```properties
# External API
TELEGRAM_BOT_TOKEN=
GEMINI_KEY=

# Database Configuration
DATABASE_HOST=
DATABASE_USERNAME=
DATABASE_PASSWORD=
```

## 🤖 Telegram Bot Setup

### Step 1: Create Your Bot
1. Open Telegram and search for `@BotFather`.
2. Start a chat and send `/newbot`.
3. Follow the instructions to set the bot name and username.
4. Copy the token provided — this will be used in your `.env` file.

### Step 2: Enable Inline Mode
1. Go to `@BotFather` > `/mybots`
2. Choose your bot > `Bot Settings` > `Inline Mode`
3. Enable inline mode so your bot can be used in other chats via `@yourbotname`.

### Step 3: Enable Inline Feedback
1. In the same `Bot Settings`, go to `Inline Feedback`
2. Enable this to allow the bot to receive feedback on inline results.

### Step 4: Set Bot Commands
Use `/setcommands` in `@BotFather` and register the following:
```bash
/start #bot description
/code #auth code verification
```

## 🌐 Webhook Setup

To connect Telegram to your local server, you'll use [ngrok](https://ngrok.com/) to expose a public HTTPS URL.

### Step 1: Start ngrok
Run this command to expose port 3000:

```bash
ngrok http 3000
```
and copy the generated HTTPS URL

### Step 2: Set the Telegram Webhook

Set the webhook using the following format:
`https://api.telegram.org/bot<TELEGRAM_BOT_TOKEN>/setWebhook?url=<YOUR_NGROK_URL>/webhook
`

## 📦 Dependency Installation

Backend (Rails)
```bash
cd backend
bundle install       #Installs Ruby gems
bin/rails db:prepare #Creates and migrates the database
```

Frontend (React)
```bash
cd frontend
npm install         #Installs frontend packages
```


## 🏃 Application Execution

Backend Server
```
cd backend
rails s
```

Frontend Development Server
```
cd frontend
npm run dev
```
---

# Tech Stack

Backend <br>
![Ruby](https://img.shields.io/badge/Ruby-3.4.8-CC342D?style=for-the-badge&logo=ruby&logoColor=white)
![Rails](https://img.shields.io/badge/Rails-8.1.2-CC0000?style=for-the-badge&logo=ruby-on-rails&logoColor=white)

Frontend<br>
![TypeScript](https://img.shields.io/badge/TypeScript-5.9.3-3178C6?style=for-the-badge&logo=typescript&logoColor=white)
![React](https://img.shields.io/badge/React-19.2.0-61DAFB?style=for-the-badge&logo=react&logoColor=black)
![Redux Toolkit](https://img.shields.io/badge/Redux_Toolkit-2.2-764ABC?style=for-the-badge&logo=redux&logoColor=white)

Database<br>
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-7-DC382D?style=for-the-badge&logo=redis&logoColor=white)

Deployment & Infra<br>
![AWS EC2](https://img.shields.io/badge/AWS_EC2-FF9900?style=for-the-badge&logo=amazonec2&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)

AI & Bot<br>
![Gemini AI](https://img.shields.io/badge/Gemini_AI-2.5_Flash-8E75C2?style=for-the-badge&logo=google-gemini&logoColor=white)
![Telegram Bot](https://img.shields.io/badge/Telegram_Bot-API-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)

---

## License
MIT License

Copyright (c) 2026 banchan_01

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.


