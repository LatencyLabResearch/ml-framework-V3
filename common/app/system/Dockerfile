FROM node:20-alpine

WORKDIR /app

# Install dependencies first for Docker layer caching
COPY package*.json ./

RUN npm ci --omit=dev

# Copy application source
COPY . .

# Application logging directory
RUN mkdir -p /app/logging/raw

# The actual port is supplied through PORT environment variable.
EXPOSE 3000

CMD ["node", "src/server/index.js"]