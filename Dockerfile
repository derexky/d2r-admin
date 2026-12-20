# Static build served by nginx, which forwards /api to the d2r-service container on the same docker network
FROM node:22-bookworm-slim AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html
# The NAS share strips other-read from the source, and public/ files are copied as-is, so nginx workers could not read them
RUN chmod -R a+rX /usr/share/nginx/html
