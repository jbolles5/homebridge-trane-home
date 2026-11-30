ARG NODE_VERSION=24.20.0
FROM node:${NODE_VERSION}-bookworm-slim
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
CMD ["npm", "test"]
