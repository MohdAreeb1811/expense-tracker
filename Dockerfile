FROM node:22-alpine AS spend-mini

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --omit=dev

COPY . .

EXPOSE 3000

USER node

CMD ["node","app.js"]