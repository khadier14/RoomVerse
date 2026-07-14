from fastapi import APIRouter

from app.api.v1 import auth, users, rooms, designs, social, marketplace, projects, chat, challenges, admin, notifications, ai

api_router = APIRouter()

api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])
api_router.include_router(users.router, prefix="/users", tags=["Users"])
api_router.include_router(rooms.router, prefix="/rooms", tags=["Rooms"])
api_router.include_router(projects.router, prefix="/projects", tags=["Projects"])
api_router.include_router(designs.router, prefix="/designs", tags=["Designs"])
api_router.include_router(social.router, prefix="/social", tags=["Social"])
api_router.include_router(marketplace.router, prefix="/marketplace", tags=["Marketplace"])
api_router.include_router(chat.router, prefix="/chat", tags=["Chat"])
api_router.include_router(challenges.router, prefix="/challenges", tags=["Challenges"])
api_router.include_router(notifications.router, prefix="/notifications", tags=["Notifications"])
api_router.include_router(ai.router, prefix="/ai", tags=["AI"])
api_router.include_router(admin.router, prefix="/admin", tags=["Admin"])