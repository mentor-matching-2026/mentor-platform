FROM node:20-alpine

WORKDIR /app

COPY platform/package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

COPY platform/ ./

RUN mkdir -p data

RUN addgroup -S appgroup && adduser -S appuser -G appgroup && \
    chown -R appuser:appgroup /app/data

USER appuser

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=15s \
    CMD wget --no-verbose --tries=1 --spider http://localhost:3000/api/health || exit 1

CMD ["node", "index.js"]
