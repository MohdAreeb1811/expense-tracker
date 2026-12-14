FROM node:20-alpine AS spend-mini

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci

COPY . .

EXPOSE 3000

CMD ["node","app.js"]