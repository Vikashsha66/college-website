# Multi-stage build for optimized production image

# Stage 1: Build stage
#FROM node:18-alpine AS builder

# Install Python and build tools for node-gyp
#RUN apk add --no-cache python3 make g++

# Create app directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
# RUN npm ci --only=production

# Copy source code
COPY . .

# Stage 2: Production stage
FROM nginx:alpine

# Install curl for health checks
RUN apk add --no-cache curl

# Remove default nginx static files
RUN rm -rf /usr/share/nginx/html/*

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Copy built application from builder stage
COPY --from=builder /app /usr/share/nginx/html

# Copy only necessary files
COPY --from=builder /app/index.html /usr/share/nginx/html/
COPY --from=builder /app/about.html /usr/share/nginx/html/
#COPY --from=builder /app/courses.html /usr/share/nginx/html/
#COPY --from=builder /app/contact.html /usr/share/nginx/html/
COPY --from=builder /app/style.css /usr/share/nginx/html/css
COPY --from=builder /app/script.js /usr/share/nginx/html/js
#COPY --from=builder /app/images /usr/share/nginx/html/images

# Create a non-root user to run nginx
RUN chown -R nginx:nginx /usr/share/nginx/html && \
    chmod -R 755 /usr/share/nginx/html

# Switch to non-root user
USER nginx

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost/ || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]