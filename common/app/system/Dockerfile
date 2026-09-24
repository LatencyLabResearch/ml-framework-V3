# Multi-arch compatible base image
FROM node:20-alpine

# Set deterministic production environment
ENV NODE_ENV=production

WORKDIR /app

# Install dependencies deterministically via package-lock.json
COPY package*.json ./

RUN npm ci --omit=dev

# Copy application source
COPY . .

# Application logging directory
RUN mkdir -p /app/logging/raw

# Expose standard default port
EXPOSE 3000

CMD ["node", "src/server/index.js"]