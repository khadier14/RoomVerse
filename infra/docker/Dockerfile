# Mobile App
FROM ubuntu:22.04 as mobile-base

ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_VERSION=3.19.0
ENV DART_VERSION=3.3.0

RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    clang \
    cmake \
    ninja-build \
    pkg-config \
    libgtk-3-dev \
    liblzma-dev \
    libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    | tar -xJ -C /opt

ENV PATH="/opt/flutter/bin:${PATH}"

RUN flutter config --enable-web --enable-linux-desktop --no-analytics
RUN flutter doctor -v

WORKDIR /app

FROM mobile-base as mobile-deps

COPY mobile/pubspec.yaml mobile/pubspec.lock ./
RUN flutter pub get

FROM mobile-deps as mobile-build

COPY mobile/ ./
RUN flutter build apk --release --split-per-abi
RUN flutter build appbundle --release
RUN flutter build ios --release --no-codesign

FROM mobile-base as mobile-test

COPY mobile/ ./
RUN flutter test --coverage
RUN flutter analyze

# Backend
FROM python:3.11-slim as backend-base

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    libpq-dev \
    libmagic-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

FROM backend-base as backend-deps

COPY backend/pyproject.toml backend/poetry.lock ./
RUN pip install poetry && poetry config virtualenvs.create false && poetry install --only main --no-interaction

FROM backend-deps as backend-dev

COPY backend/pyproject.toml backend/poetry.lock ./
RUN poetry install --no-interaction

COPY backend/ ./
EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]

FROM backend-deps as backend-prod

COPY backend/ ./
RUN python -m compileall -q app/
EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]

# AI Services
FROM nvidia/cuda:12.1-runtime-ubuntu22.04 as ai-base

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    git \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgl1-mesa-glx \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

FROM ai-base as ai-deps

COPY ai_services/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

FROM ai-deps as ai-prod

COPY ai_services/ ./
EXPOSE 8001

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8001", "--workers", "2"]

# Frontend Web
FROM node:20-alpine as web-base

WORKDIR /app

FROM web-base as web-deps

COPY web/package.json web/package-lock.json ./
RUN npm ci

FROM web-deps as web-build

COPY web/ ./
RUN npm run build

FROM nginx:alpine as web-prod

COPY --from=web-build /app/dist /usr/share/nginx/html
COPY web/nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

# Nginx Reverse Proxy
FROM nginx:alpine as nginx-proxy

COPY infra/nginx/nginx.conf /etc/nginx/nginx.conf
COPY infra/nginx/conf.d /etc/nginx/conf.d
EXPOSE 80 443

CMD ["nginx", "-g", "daemon off;"]