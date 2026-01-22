# 노드 버전 지정
FROM node:20-alpine AS build

WORKDIR /app

# 패키지 설치
COPY package.json package-lock.json ./
RUN npm install

# 빌드
COPY . .
RUN npm run build

# 서빙도구로 nginx 사용
FROM nginx:stable-alpine

# 빌드된 정적파일 nginx 폴더로 복사
COPY --from=build /app/dist /usr/share/nginx/html

# Nginx 설정파일 복사
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 80번 포트로 nginx가 http 요청 받음
EXPOSE 80
EXPOSE 443

# nginx 켜두기
CMD ["nginx", "-g", "daemon off;"]
