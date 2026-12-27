
# 1. 빌드 환경
FROM ubuntu:24.04 AS build

WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libasio-dev \
    libsqlite3-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 프로젝트 복사
COPY . .

# CMake 빌드
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release

RUN cmake --build build -j2

# 2. 실행 환경
FROM ubuntu:24.04

WORKDIR /app

RUN apt-get update && apt-get install -y \
    libsqlite3-0 \
    && rm -rf /var/lib/apt/lists/*

# 실행 파일 복사
COPY --from=build /app/build/main /app/main

# HTML, CSS 복사
COPY templates /app/templates

# 초기 데이터베이스 복사
COPY poems.db /app/poems.db

# Render 기본 포트
ENV PORT=10000

EXPOSE 10000

CMD ["./main"]
