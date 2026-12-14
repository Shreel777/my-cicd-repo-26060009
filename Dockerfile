
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production --ignore-scripts
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci



EXPOSE 9001
CMD ["node", "dist/index.js"]
