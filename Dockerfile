# 基于纯 Go 静态编译 ZhenGuoJian-Web（含 FFmpeg 实时转码支持）
# 兼容 VPS、NAS、Render Free 与 Hugging Face Spaces（通过环境变量 PORT 自动适配）
FROM golang:1.24-alpine AS builder

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download

COPY core ./core
COPY web ./web
COPY VERSION ./VERSION

RUN set -eu; \
    APP_VER="$(cat VERSION | tr -d '[:space:]')"; \
    CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X main.appVersion=${APP_VER}" -o /out/zhenguojian-web ./web

FROM alpine:3.20

RUN apk add --no-cache ffmpeg ca-certificates tzdata

ENV TZ=Asia/Shanghai \
    ZGJ_DATA_DIR=/app/data \
    ZGJ_NO_OPEN=1 \
    PORT=7080

WORKDIR /app
COPY --from=builder /out/zhenguojian-web /app/zhenguojian-web

# 兼容使用非 root 用户运行的容器平台（如 Hugging Face Spaces）
RUN mkdir -p /app/data/downloads && chmod -R 777 /app/data

EXPOSE 7080
VOLUME ["/app/data"]

CMD ["/app/zhenguojian-web", "-open=false"]
