# XAUUSD AI Gold Analysis - Production Dockerfile
# Multi-stage build for optimized production image
# 
# Note: For full production deployment with Nginx, use files in deploy/ directory:
#   - deploy/Dockerfile.prod
#   - deploy/docker-compose.prod.yml
#   - deploy/docker-compose.nginx.yml
#
# This file is for simple Docker deployment without Nginx reverse proxy.

# ============================
# Stage 1: Builder
# ============================
FROM node:22-bookworm-slim AS builder

WORKDIR /app

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
  git \
  ca-certificates \
  && rm -rf /var/lib/apt/lists/*

# Enable corepack for pnpm
RUN corepack enable

# Copy dependency files
COPY package.json pnpm-lock.yaml ./

# Install all dependencies (including devDependencies for build)
RUN pnpm install --frozen-lockfile

# Copy source code
COPY . .

# Build the application
RUN pnpm build

# ============================
# Stage 2: Production
# ============================
FROM node:22-bookworm-slim AS production

WORKDIR /app

# Install runtime dependencies only
RUN apt-get update && apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  && rm -rf /var/lib/apt/lists/*

# Enable corepack for pnpm
RUN corepack enable

# Create non-root user for security
ARG APP_UID=10001
ARG APP_GID=10001
RUN groupadd --gid ${APP_GID} app \
  && useradd --uid ${APP_UID} --gid ${APP_GID} --create-home --shell /bin/bash app

# Copy dependency files and install production dependencies only
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --prod \
  && pnpm store prune

# Copy built application from builder stage
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/server ./server
COPY --from=builder /app/scripts ./scripts
COPY --from=builder /app/public ./public

# Create data directories and set permissions
RUN mkdir -p /app/data /app/logs \
  && chown -R app:app /app

# Set environment
ENV NODE_ENV=production
ENV HOME=/home/app
ENV DB_PATH=/app/data/xauusd.sqlite
ENV LOGS_DIR=/app/logs

# Switch to non-root user
USER app

# Expose application port
EXPOSE 8790

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:8790/api/health || exit 1

# Start the application
CMD ["pnpm", "start"]
