FROM --platform=$BUILDPLATFORM node:26-alpine3.23 AS builder
RUN npm install -g corepack && corepack enable && yarn set version stable
ENV NODE_ENV=production
ENV EXPO_NO_TELEMETRY=true
WORKDIR /app

# Yarn stuff
COPY ./front/.yarnrc.yml ./front/*.lock  ./
COPY ./front/package.json ./
RUN yarn install

COPY ./front/ ./
RUN yarn run expo export -p web


FROM --platform=${TARGETARCH} nginx:1.31.10-alpine AS runner
EXPOSE 80
COPY <<EOF /etc/nginx/conf.d/default.conf
server {
  listen 80;
  access_log off;

  root /app;
  index index.html;


  location / {
    try_files \$uri \$uri/ /index.html;
  }
}
EOF

COPY --from=builder /app/dist /app
