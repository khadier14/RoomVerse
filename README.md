<<<<<<< HEAD
# RoomVerse AI - AI-Powered 3D Interior Design & Social Platform

A production-ready cross-platform mobile application that uses AI, Computer Vision, AR, and 3D Reconstruction to transform real-world rooms into interactive digital twins.

## 🏗️ Architecture Overview

```
roomverse_ai/
├── mobile/                 # Flutter app (Clean Architecture)
├── backend/                # FastAPI backend
├── ai_services/            # AI/ML microservices
├── infra/                  # Infrastructure as Code
│   ├── docker/             # Docker Compose & Dockerfiles
│   ├── kubernetes/         # K8s manifests
│   └── ci-cd/              # GitHub Actions workflows
└── docs/                   # Documentation
```

## 🚀 Quick Start

### Prerequisites
- Flutter 3.19+
- Python 3.11+
- Docker & Docker Compose
- PostgreSQL 16+
- Redis 7+
- Node.js 20+ (for web)

### Local Development

1. **Clone and setup environment**
```bash
git clone https://github.com/roomverse/roomverse_ai.git
cd roomverse_ai
cp .env.example .env
```

2. **Start infrastructure**
```bash
cd infra/docker
docker-compose up -d
```

3. **Backend**
```bash
cd backend
poetry install
poetry run alembic upgrade head
poetry run uvicorn app.main:app --reload
```

4. **Mobile**
```bash
cd mobile
flutter pub get
flutter run
```

5. **AI Services**
```bash
cd ai_services
pip install -r requirements.txt
uvicorn main:app --reload --port 8001
```

## 📱 Mobile App Structure (Clean Architecture)

```
mobile/lib/
├── core/                   # Core utilities, config, DI, errors
│   ├── config/            # App configuration
│   ├── di/                # Dependency injection (GetIt)
│   ├── errors/            # Failures & exceptions
│   ├── router/            # GoRouter configuration
│   ├── services/          # Core services (auth, storage, network, AR, AI)
│   ├── theme/             # Material 3 theming
│   └── utils/             # Helpers, extensions, constants
├── data/                   # Data layer
│   ├── datasources/       # Remote (API, Supabase), Local (Drift, Hive)
│   ├── models/            # DTOs with JSON serialization
│   ├── mappers/           # Domain ↔ Data conversion
│   └── repositories/      # Repository implementations
├── domain/                 # Domain layer (pure Dart)
│   ├── entities/          # Business objects
│   ├── repositories/      # Repository interfaces
│   └── usecases/          # Business logic (single responsibility)
└── presentation/           # Presentation layer
    ├── providers/         # Riverpod state management
    ├── routes/            # Route definitions
    ├── screens/           # Feature screens
    ├── themes/            # UI themes
    ├── widgets/           # Reusable components
    └── navigation/        # Navigation helpers
```

## 🔧 Backend Structure

```
backend/app/
├── api/v1/                # API routes
│   ├── auth/              # Authentication endpoints
│   ├── users/             # User management
│   ├── rooms/             # Room scanning & processing
│   ├── designs/           # AI design generation
│   ├── projects/          # Project management
│   ├── social/            # Social features
│   ├── marketplace/       # Marketplace
│   ├── chat/              # Messaging
│   ├── challenges/        # Design challenges
│   ├── admin/             # Admin panel
│   └── ai/                # AI inference endpoints
├── core/                  # Core configuration
│   ├── config.py          # Settings management
│   ├── database.py        # SQLAlchemy setup
│   ├── redis.py           # Redis client
│   ├── security.py        # JWT, password hashing
│   ├── exceptions.py      # Custom exceptions
│   └── middleware.py      # Request logging, rate limiting
├── models/                # SQLAlchemy models
├── schemas/               # Pydantic schemas
├── services/              # Business logic services
│   ├── auth/              # Authentication service
│   ├── ai/                # AI model management
│   ├── ar/                # AR processing
│   ├── storage/           # File storage (S3/MinIO)
│   ├── notification/      # Push/email notifications
│   └── analytics/         # Event tracking
└── utils/                 # Helpers
```

## 🤖 AI Services

```
ai_services/
├── detection/             # YOLOv11 object detection
├── segmentation/          # SAM2 segmentation
├── depth/                 # Depth Anything V2
├── layout/                # HorizonNet room layout
├── reconstruction/        # Gaussian Splatting, NeRF, TSDF
├── generation/            # FLUX, SDXL image generation
├── llm/                   # GPT-5.5 design chatbot
├── embedding/             # CLIP embeddings
└── api/                   # FastAPI inference endpoints
```

## 🔐 Authentication Flow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Client    │────▶│  Backend    │────▶│  Supabase   │
│  (Flutter)  │     │  (FastAPI)  │     │    Auth     │
└─────────────┘     └─────────────┘     └─────────────┘
       │                   │                   │
       │  Email/Password   │                   │
       │  Google/Apple     │                   │
       │  Phone OTP        │                   │
       │  Guest Mode       │                   │
       ▼                   ▼                   ▼
┌─────────────────────────────────────────────────────┐
│                  JWT Tokens                         │
│  Access (15min) + Refresh (7 days) + 2FA (optional) │
└─────────────────────────────────────────────────────┘
```

## 🗄️ Database Schema (Key Tables)

- **users** - Profiles, roles, verification, stats
- **rooms** - Scanned rooms with 3D data
- **projects** - User design projects with versioning
- **designs** - AI-generated designs
- **posts** - Social feed content
- **comments/likes/saves/shares** - Social interactions
- **follows** - User relationships
- **conversations/messages** - Private messaging
- **challenges/entries** - Design competitions
- **marketplace_items/orders** - Creator economy
- **notifications** - Real-time alerts
- **achievements** - Gamification

## 🎯 Key Features Implementation

### Room Scanning
- ARCore/ARKit + LiDAR fusion
- Real-time plane detection
- Point cloud → Mesh reconstruction
- GLB/USDZ/OBJ export

### AI Design Pipeline
```
Room Scan → Object Detection → Layout Analysis 
    → Style Transfer → Furniture Placement 
    → Lighting Simulation → Render Output
```

### Social Platform
- Feed algorithm (recency + engagement + preferences)
- Real-time via Supabase Realtime
- Remix feature (style transfer to user's room)
- Challenges with leaderboards

### AR Visualization
- Unity AR Foundation integration
- Real-time material/lighting preview
- Furniture placement with physics
- Before/After slider

## 📦 Deployment

### Staging
```bash
kubectl apply -f infra/kubernetes/staging/
```

### Production (Blue-Green)
```bash
kubectl apply -f infra/kubernetes/production/
# Traffic switch via kubectl patch service
```

## 🧪 Testing

```bash
# Mobile
flutter test --coverage
flutter drive --target=test_driver/app.dart

# Backend
pytest --cov=app --cov-report=html

# AI Services
pytest --cov=. --cov-report=xml
```

## 📊 Monitoring

- **Metrics**: Prometheus + Grafana
- **Logs**: ELK Stack (Elasticsearch, Logstash, Kibana)
- **Traces**: Jaeger
- **Errors**: Sentry
- **Uptime**: UptimeRobot

## 🔒 Security

- JWT with short expiry + refresh rotation
- OAuth2 (Google, Apple)
- Rate limiting (SlowAPI)
- Input validation (Pydantic)
- HTTPS everywhere
- Encrypted WebSocket for chat
- Role-based access control

## 📈 Performance Targets

| Metric | Target |
|--------|--------|
| App launch | < 3s |
| Room scan | < 30s |
| AR rendering | 60 FPS |
| API p95 latency | < 200ms |
| AI inference | < 10s |
| Bundle size | < 50MB |

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

## 🙏 Acknowledgments

- Flutter & Dart teams
- FastAPI & SQLAlchemy communities
- PyTorch, HuggingFace, Ultralytics
- Supabase for backend infrastructure
- Unity AR Foundation

---

Built with ❤️ by the RoomVerse Team
=======
# RoomVerse
>>>>>>> bad933640eceebbc986c292b49b1b4743a184b23
