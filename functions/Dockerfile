# Use a lightweight Node.js base image
FROM node:18-slim

# Create app directory
WORKDIR /usr/src/app

# Install dependencies
COPY package*.json ./
RUN npm install

# Copy application files
COPY . .

# Run the application
CMD ["node", "cv-collection-deadline.js"]
