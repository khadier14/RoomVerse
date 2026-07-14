import enum
from datetime import datetime
from typing import Optional, List
from uuid import UUID, uuid4

from sqlalchemy import (
    String,
    Text,
    DateTime,
    ForeignKey,
    Enum,
    Boolean,
    Integer,
    Float,
    JSON,
    Index,
    UniqueConstraint,
    CheckConstraint,
    func,
)
from sqlalchemy.dialects.postgresql import UUID as PG_UUID, ARRAY
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class UserRole(str, enum.Enum):
    GUEST = "guest"
    USER = "user"
    DESIGNER = "designer"
    ADMIN = "admin"


class UserStatus(str, enum.Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    SUSPENDED = "suspended"
    PENDING_VERIFICATION = "pending_verification"


class DesignStyle(str, enum.Enum):
    MODERN = "modern"
    MINIMALIST = "minimalist"
    LUXURY = "luxury"
    SCANDINAVIAN = "scandinavian"
    JAPANESE = "japanese"
    INDUSTRIAL = "industrial"
    CONTEMPORARY = "contemporary"
    VINTAGE = "vintage"
    TRADITIONAL = "traditional"
    SMART_HOME = "smart_home"
    GAMING = "gaming"
    OFFICE = "office"
    KIDS = "kids"
    HOTEL = "hotel"
    FARMHOUSE = "farmhouse"
    BOHEMIAN = "bohemian"


class RoomType(str, enum.Enum):
    LIVING_ROOM = "living_room"
    BEDROOM = "bedroom"
    KITCHEN = "kitchen"
    BATHROOM = "bathroom"
    DINING_ROOM = "dining_room"
    OFFICE = "office"
    GAMING_ROOM = "gaming_room"
    KIDS_ROOM = "kids_room"
    BALCONY = "balcony"
    HALLWAY = "hallway"
    ENTRYWAY = "entryway"
    LAUNDRY = "laundry"
    GARAGE = "garage"
    BASEMENT = "basement"
    ATTIC = "attic"
    OTHER = "other"


class ProjectStatus(str, enum.Enum):
    DRAFT = "draft"
    SCANNING = "scanning"
    PROCESSING = "processing"
    READY = "ready"
    DESIGNING = "designing"
    COMPLETED = "completed"
    ARCHIVED = "archived"


class PostType(str, enum.Enum):
    PHOTO = "photo"
    VIDEO = "video"
    MODEL_3D = "model_3d"
    AR_RECORDING = "ar_recording"
    BEFORE_AFTER = "before_after"
    PROJECT = "project"


class ChallengeStatus(str, enum.Enum):
    UPCOMING = "upcoming"
    ACTIVE = "active"
    VOTING = "voting"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class MarketplaceItemType(str, enum.Enum):
    MODEL_3D = "model_3d"
    WALLPAPER = "wallpaper"
    FURNITURE_PACK = "furniture_pack"
    LIGHTING_PRESET = "lighting_preset"
    AI_TEMPLATE = "ai_template"
    TEXTURE = "texture"


class OrderStatus(str, enum.Enum):
    PENDING = "pending"
    PROCESSING = "processing"
    COMPLETED = "completed"
    FAILED = "failed"
    REFUNDED = "refunded"
    CANCELLED = "cancelled"


class NotificationType(str, enum.Enum):
    LIKE = "like"
    COMMENT = "comment"
    FOLLOW = "follow"
    MESSAGE = "message"
    MENTION = "mention"
    CHALLENGE_RESULT = "challenge_result"
    AI_SUGGESTION = "ai_suggestion"
    SYSTEM = "system"
    ORDER_UPDATE = "order_update"
    REMIX = "remix"


class User(Base):
    __tablename__ = "users"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=False)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True, nullable=False)
    hashed_password: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    display_name: Mapped[str] = mapped_column(String(100), nullable=False)
    bio: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    avatar_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    cover_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    country: Mapped[Optional[str]] = mapped_column(String(2), nullable=True)
    preferred_style: Mapped[Optional[DesignStyle]] = mapped_column(Enum(DesignStyle), nullable=True)
    role: Mapped[UserRole] = mapped_column(Enum(UserRole), default=UserRole.USER, nullable=False)
    status: Mapped[UserStatus] = mapped_column(Enum(UserStatus), default=UserStatus.PENDING_VERIFICATION, nullable=False)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_designer_verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    email_verified_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    last_login_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    followers_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    following_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    posts_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    projects_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    saved_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    oauth_providers: Mapped[List["UserOAuth"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    sessions: Mapped[List["UserSession"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    rooms: Mapped[List["Room"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    projects: Mapped[List["Project"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    designs: Mapped[List["Design"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    posts: Mapped[List["Post"]] = relationship(back_populates="author", cascade="all, delete-orphan")
    comments: Mapped[List["Comment"]] = relationship(back_populates="author", cascade="all, delete-orphan")
    likes: Mapped[List["Like"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    saves: Mapped[List["Save"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    followers: Mapped[List["Follow"]] = relationship(back_populates="follower", foreign_keys="Follow.follower_id", cascade="all, delete-orphan")
    following: Mapped[List["Follow"]] = relationship(back_populates="following", foreign_keys="Follow.following_id", cascade="all, delete-orphan")
    messages_sent: Mapped[List["Message"]] = relationship(back_populates="sender", foreign_keys="Message.sender_id", cascade="all, delete-orphan")
    messages_received: Mapped[List["Message"]] = relationship(back_populates="receiver", foreign_keys="Message.receiver_id", cascade="all, delete-orphan")
    conversations_as_user1: Mapped[List["Conversation"]] = relationship(back_populates="user1", foreign_keys="Conversation.user1_id", cascade="all, delete-orphan")
    conversations_as_user2: Mapped[List["Conversation"]] = relationship(back_populates="user2", foreign_keys="Conversation.user2_id", cascade="all, delete-orphan")
    notifications: Mapped[List["Notification"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    achievements: Mapped[List["UserAchievement"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    challenge_entries: Mapped[List["ChallengeEntry"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    marketplace_items: Mapped[List["MarketplaceItem"]] = relationship(back_populates="seller", cascade="all, delete-orphan")
    orders: Mapped[List["Order"]] = relationship(back_populates="buyer", cascade="all, delete-orphan")
    reviews: Mapped[List["Review"]] = relationship(back_populates="user", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_users_email_status", "email", "status"),
        Index("ix_users_username_status", "username", "status"),
        Index("ix_users_role_status", "role", "status"),
        CheckConstraint("length(username) >= 3", name="check_username_length"),
    )


class UserOAuth(Base):
    __tablename__ = "user_oauth"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    provider: Mapped[str] = mapped_column(String(50), nullable=False)
    provider_user_id: Mapped[str] = mapped_column(String(255), nullable=False)
    access_token: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    refresh_token: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    expires_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="oauth_providers")
    
    __table_args__ = (
        UniqueConstraint("provider", "provider_user_id", name="uq_oauth_provider_user"),
        Index("ix_user_oauth_user_provider", "user_id", "provider"),
    )


class UserSession(Base):
    __tablename__ = "user_sessions"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    token_hash: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=False)
    device_info: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    ip_address: Mapped[Optional[str]] = mapped_column(String(45), nullable=True)
    user_agent: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    revoked_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    user: Mapped["User"] = relationship(back_populates="sessions")
    
    __table_args__ = (
        Index("ix_user_sessions_user_expires", "user_id", "expires_at"),
    )


class Room(Base):
    __tablename__ = "rooms"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    room_type: Mapped[RoomType] = mapped_column(Enum(RoomType), nullable=False)
    width: Mapped[float] = mapped_column(Float, nullable=False)
    length: Mapped[float] = mapped_column(Float, nullable=False)
    height: Mapped[float] = mapped_column(Float, nullable=False)
    area: Mapped[float] = mapped_column(Float, nullable=False)
    volume: Mapped[float] = mapped_column(Float, nullable=False)
    mesh_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    texture_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    point_cloud_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    floor_plan_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    glb_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    usdz_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    obj_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    scan_data: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    detected_objects: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    walls: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    windows: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    doors: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    floor: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    ceiling: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    lighting_conditions: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    scan_duration_seconds: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    scan_quality_score: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    device_type: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    has_lidar: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_processed: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    processing_status: Mapped[str] = mapped_column(String(50), default="pending", nullable=False)
    processing_error: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    user: Mapped["User"] = relationship(back_populates="rooms")
    projects: Mapped[List["Project"]] = relationship(back_populates="room", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_rooms_user_type", "user_id", "room_type"),
        Index("ix_rooms_user_created", "user_id", "created_at"),
    )


class Project(Base):
    __tablename__ = "projects"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    room_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("rooms.id", ondelete="CASCADE"), nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    status: Mapped[ProjectStatus] = mapped_column(Enum(ProjectStatus), default=ProjectStatus.DRAFT, nullable=False)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    original_room_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    designed_room_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    before_after_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    budget_min: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    budget_max: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    preferred_styles: Mapped[Optional[List[DesignStyle]]] = mapped_column(ARRAY(Enum(DesignStyle)), nullable=True)
    is_public: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    views_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    likes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    saves_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    shares_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    parent_project_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id"), nullable=True)
    metadata: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    published_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    user: Mapped["User"] = relationship(back_populates="projects")
    room: Mapped["Room"] = relationship(back_populates="projects")
    designs: Mapped[List["Design"]] = relationship(back_populates="project", cascade="all, delete-orphan")
    posts: Mapped[List["Post"]] = relationship(back_populates="project", cascade="all, delete-orphan")
    versions: Mapped[List["ProjectVersion"]] = relationship(back_populates="project", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_projects_user_status", "user_id", "status"),
        Index("ix_projects_room_user", "room_id", "user_id"),
        Index("ix_projects_public_featured", "is_public", "is_featured"),
        Index("ix_projects_parent", "parent_project_id"),
    )


class ProjectVersion(Base):
    __tablename__ = "project_versions"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    project_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False)
    version_number: Mapped[int] = mapped_column(Integer, nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    room_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    changes_summary: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    design_data: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    is_current: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    project: Mapped["Project"] = relationship(back_populates="versions")
    
    __table_args__ = (
        UniqueConstraint("project_id", "version_number", name="uq_project_version"),
        Index("ix_project_versions_project_current", "project_id", "is_current"),
    )


class Design(Base):
    __tablename__ = "designs"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    project_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    style: Mapped[DesignStyle] = mapped_column(Enum(DesignStyle), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    prompt: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    ai_model: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    generation_params: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    room_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    before_after_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    furniture_items: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    wall_treatments: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    lighting_setup: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    color_palette: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    estimated_cost: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    is_ai_generated: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_favorite: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    likes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    saves_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    shares_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    user: Mapped["User"] = relationship(back_populates="designs")
    project: Mapped["Project"] = relationship(back_populates="designs")
    posts: Mapped[List["Post"]] = relationship(back_populates="design", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_designs_user_style", "user_id", "style"),
        Index("ix_designs_project_user", "project_id", "user_id"),
        Index("ix_designs_ai_style", "is_ai_generated", "style"),
    )


class FurnitureCatalog(Base):
    __tablename__ = "furniture_catalog"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    category: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    subcategory: Mapped[Optional[str]] = mapped_column(String(50), nullable=True, index=True)
    brand: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    model_number: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    dimensions: Mapped[dict] = mapped_column(JSON, nullable=False)
    model_url: Mapped[str] = mapped_column(String(500), nullable=False)
    texture_urls: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    thumbnail_url: Mapped[str] = mapped_column(String(500), nullable=False)
    price: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    currency: Mapped[str] = mapped_column(String(3), default="USD", nullable=False)
    purchase_urls: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    colors: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    materials: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    styles: Mapped[Optional[List[DesignStyle]]] = mapped_column(ARRAY(Enum(DesignStyle)), nullable=True)
    tags: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    views_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    purchases_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rating: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    review_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    __table_args__ = (
        Index("ix_furniture_category_active", "category", "is_active"),
        Index("ix_furniture_style_active", "styles", "is_active"),
        Index("ix_furniture_price", "price"),
    )


class Post(Base):
    __tablename__ = "posts"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    author_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    project_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id", ondelete="SET NULL"), nullable=True)
    design_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("designs.id", ondelete="SET NULL"), nullable=True)
    post_type: Mapped[PostType] = mapped_column(Enum(PostType), nullable=False)
    caption: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    media_urls: Mapped[List[str]] = mapped_column(ARRAY(String), nullable=False)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    room_type: Mapped[Optional[RoomType]] = mapped_column(Enum(RoomType), nullable=True)
    style_tags: Mapped[Optional[List[DesignStyle]]] = mapped_column(ARRAY(Enum(DesignStyle)), nullable=True)
    hashtags: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    mentions: Mapped[Optional[List[UUID]]] = mapped_column(ARRAY(PG_UUID(as_uuid=True)), nullable=True)
    location: Mapped[Optional[str]] = mapped_column(String(200), nullable=True)
    is_public: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    allow_comments: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    allow_remix: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    likes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    comments_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    saves_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    shares_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    views_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    moderation_status: Mapped[str] = mapped_column(String(50), default="approved", nullable=False)
    moderation_notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    published_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    author: Mapped["User"] = relationship(back_populates="posts")
    project: Mapped[Optional["Project"]] = relationship(back_populates="posts")
    design: Mapped[Optional["Design"]] = relationship(back_populates="posts")
    comments: Mapped[List["Comment"]] = relationship(back_populates="post", cascade="all, delete-orphan")
    likes: Mapped[List["Like"]] = relationship(back_populates="post", cascade="all, delete-orphan")
    saves: Mapped[List["Save"]] = relationship(back_populates="post", cascade="all, delete-orphan")
    shares: Mapped[List["Share"]] = relationship(back_populates="post", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_posts_author_created", "author_id", "created_at"),
        Index("ix_posts_type_public_created", "post_type", "is_public", "created_at"),
        Index("ix_posts_room_style", "room_type", "style_tags"),
        Index("ix_posts_featured_published", "is_featured", "published_at"),
    )


class Comment(Base):
    __tablename__ = "comments"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    post_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=False)
    author_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    parent_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("comments.id", ondelete="CASCADE"), nullable=True)
    content: Mapped[str] = mapped_column(Text, nullable=False)
    mentions: Mapped[Optional[List[UUID]]] = mapped_column(ARRAY(PG_UUID(as_uuid=True)), nullable=True)
    likes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_edited: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    moderation_status: Mapped[str] = mapped_column(String(50), default="approved", nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    deleted_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    post: Mapped["Post"] = relationship(back_populates="comments")
    author: Mapped["User"] = relationship(back_populates="comments")
    replies: Mapped[List["Comment"]] = relationship(back_populates="parent", cascade="all, delete-orphan")
    parent: Mapped[Optional["Comment"]] = relationship(back_populates="replies", remote_side=[id])
    likes: Mapped[List["Like"]] = relationship(back_populates="comment", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_comments_post_created", "post_id", "created_at"),
        Index("ix_comments_author_created", "author_id", "created_at"),
        Index("ix_comments_parent_created", "parent_id", "created_at"),
    )


class Like(Base):
    __tablename__ = "likes"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    post_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=True)
    comment_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("comments.id", ondelete="CASCADE"), nullable=True)
    design_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("designs.id", ondelete="CASCADE"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="likes")
    post: Mapped[Optional["Post"]] = relationship(back_populates="likes")
    comment: Mapped[Optional["Comment"]] = relationship(back_populates="likes")
    design: Mapped[Optional["Design"]] = relationship(back_populates="likes")
    
    __table_args__ = (
        UniqueConstraint("user_id", "post_id", name="uq_like_user_post"),
        UniqueConstraint("user_id", "comment_id", name="uq_like_user_comment"),
        UniqueConstraint("user_id", "design_id", name="uq_like_user_design"),
        Index("ix_likes_post_created", "post_id", "created_at"),
        Index("ix_likes_comment_created", "comment_id", "created_at"),
        Index("ix_likes_design_created", "design_id", "created_at"),
    )


class Save(Base):
    __tablename__ = "saves"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    post_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=True)
    design_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("designs.id", ondelete="CASCADE"), nullable=True)
    project_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id", ondelete="CASCADE"), nullable=True)
    collection_name: Mapped[Optional[str]] = mapped_column(String(100), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="saves")
    post: Mapped[Optional["Post"]] = relationship(back_populates="saves")
    design: Mapped[Optional["Design"]] = relationship(back_populates="saves")
    project: Mapped[Optional["Project"]] = relationship(back_populates="saves")
    
    __table_args__ = (
        UniqueConstraint("user_id", "post_id", name="uq_save_user_post"),
        UniqueConstraint("user_id", "design_id", name="uq_save_user_design"),
        UniqueConstraint("user_id", "project_id", name="uq_save_user_project"),
        Index("ix_saves_user_collection", "user_id", "collection_name"),
    )


class Share(Base):
    __tablename__ = "shares"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    post_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=False)
    platform: Mapped[str] = mapped_column(String(50), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="shares")
    post: Mapped["Post"] = relationship(back_populates="shares")
    
    __table_args__ = (
        Index("ix_shares_post_platform", "post_id", "platform"),
        Index("ix_shares_user_created", "user_id", "created_at"),
    )


class Follow(Base):
    __tablename__ = "follows"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    follower_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    following_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    follower: Mapped["User"] = relationship(back_populates="followers", foreign_keys=[follower_id])
    following: Mapped["User"] = relationship(back_populates="following", foreign_keys=[following_id])
    
    __table_args__ = (
        UniqueConstraint("follower_id", "following_id", name="uq_follow_unique"),
        Index("ix_follows_follower_created", "follower_id", "created_at"),
        Index("ix_follows_following_created", "following_id", "created_at"),
        CheckConstraint("follower_id != following_id", name="check_no_self_follow"),
    )


class Conversation(Base):
    __tablename__ = "conversations"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user1_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    user2_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    last_message_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), nullable=True)
    last_message_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    unread_count_user1: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    unread_count_user2: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    user1: Mapped["User"] = relationship(back_populates="conversations_as_user1", foreign_keys=[user1_id])
    user2: Mapped["User"] = relationship(back_populates="conversations_as_user2", foreign_keys=[user2_id])
    messages: Mapped[List["Message"]] = relationship(back_populates="conversation", cascade="all, delete-orphan")
    
    __table_args__ = (
        UniqueConstraint("user1_id", "user2_id", name="uq_conversation_users"),
        Index("ix_conversations_user1_updated", "user1_id", "updated_at"),
        Index("ix_conversations_user2_updated", "user2_id", "updated_at"),
        CheckConstraint("user1_id < user2_id", name="check_user_order"),
    )


class Message(Base):
    __tablename__ = "messages"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    conversation_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("conversations.id", ondelete="CASCADE"), nullable=False)
    sender_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    receiver_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    content: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    message_type: Mapped[str] = mapped_column(String(50), default="text", nullable=False)
    media_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    media_type: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    metadata: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    is_read: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    read_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    is_deleted_sender: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_deleted_receiver: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    reply_to_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("messages.id"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    conversation: Mapped["Conversation"] = relationship(back_populates="messages")
    sender: Mapped["User"] = relationship(back_populates="messages_sent", foreign_keys=[sender_id])
    receiver: Mapped["User"] = relationship(back_populates="messages_received", foreign_keys=[receiver_id])
    reply_to: Mapped[Optional["Message"]] = relationship(back_populates="replies", remote_side=[id])
    replies: Mapped[List["Message"]] = relationship(back_populates="reply_to", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_messages_conversation_created", "conversation_id", "created_at"),
        Index("ix_messages_sender_created", "sender_id", "created_at"),
        Index("ix_messages_receiver_read", "receiver_id", "is_read"),
    )


class Notification(Base):
    __tablename__ = "notifications"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    type: Mapped[NotificationType] = mapped_column(Enum(NotificationType), nullable=False)
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    data: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    actor_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id"), nullable=True)
    post_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("posts.id"), nullable=True)
    comment_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("comments.id"), nullable=True)
    design_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("designs.id"), nullable=True)
    challenge_id: Mapped[Optional[UUID]] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("challenges.id"), nullable=True)
    is_read: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    read_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    push_sent: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    email_sent: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="notifications")
    actor: Mapped[Optional["User"]] = relationship(foreign_keys=[actor_id])
    
    __table_args__ = (
        Index("ix_notifications_user_read_created", "user_id", "is_read", "created_at"),
        Index("ix_notifications_type_created", "type", "created_at"),
    )


class Challenge(Base):
    __tablename__ = "challenges"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    brief: Mapped[str] = mapped_column(Text, nullable=False)
    room_type: Mapped[RoomType] = mapped_column(Enum(RoomType), nullable=False)
    style_tags: Mapped[Optional[List[DesignStyle]]] = mapped_column(ARRAY(Enum(DesignStyle)), nullable=True)
    budget_min: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    budget_max: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    banner_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    status: Mapped[ChallengeStatus] = mapped_column(Enum(ChallengeStatus), default=ChallengeStatus.UPCOMING, nullable=False)
    start_date: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    end_date: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    voting_end_date: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    prizes: Mapped[Optional[List[dict]]] = mapped_column(ARRAY(JSON), nullable=True)
    rules: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    max_entries_per_user: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    entries_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    entries: Mapped[List["ChallengeEntry"]] = relationship(back_populates="challenge", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_challenges_status_dates", "status", "start_date", "end_date"),
        Index("ix_challenges_room_featured", "room_type", "is_featured"),
    )


class ChallengeEntry(Base):
    __tablename__ = "challenge_entries"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    challenge_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("challenges.id", ondelete="CASCADE"), nullable=False)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    project_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("projects.id", ondelete="CASCADE"), nullable=False)
    title: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    thumbnail_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    votes_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rank: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    prize_won: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    status: Mapped[str] = mapped_column(String(50), default="submitted", nullable=False)
    submitted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    challenge: Mapped["Challenge"] = relationship(back_populates="entries")
    user: Mapped["User"] = relationship(back_populates="challenge_entries")
    
    __table_args__ = (
        UniqueConstraint("challenge_id", "user_id", name="uq_challenge_entry_user"),
        Index("ix_challenge_entries_challenge_votes", "challenge_id", "votes_count"),
        Index("ix_challenge_entries_user_status", "user_id", "status"),
    )


class MarketplaceItem(Base):
    __tablename__ = "marketplace_items"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    seller_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    item_type: Mapped[MarketplaceItemType] = mapped_column(Enum(MarketplaceItemType), nullable=False)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    preview_urls: Mapped[List[str]] = mapped_column(ARRAY(String), nullable=False)
    download_url: Mapped[Optional[str]] = mapped_column(String(500), nullable=True)
    file_size_mb: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    file_format: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    dimensions: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    price: Mapped[float] = mapped_column(Float, nullable=False)
    currency: Mapped[str] = mapped_column(String(3), default="USD", nullable=False)
    royalty_rate: Mapped[float] = mapped_column(Float, default=0.1, nullable=False)
    tags: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    styles: Mapped[Optional[List[DesignStyle]]] = mapped_column(ARRAY(Enum(DesignStyle)), nullable=True)
    compatible_rooms: Mapped[Optional[List[RoomType]]] = mapped_column(ARRAY(Enum(RoomType)), nullable=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_approved: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    moderation_notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    views_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    purchases_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rating: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    review_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    published_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    
    seller: Mapped["User"] = relationship(back_populates="marketplace_items")
    orders: Mapped[List["Order"]] = relationship(back_populates="item", cascade="all, delete-orphan")
    reviews: Mapped[List["Review"]] = relationship(back_populates="item", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_marketplace_seller_active", "seller_id", "is_active"),
        Index("ix_marketplace_type_active_approved", "item_type", "is_active", "is_approved"),
        Index("ix_marketplace_featured_active", "is_featured", "is_active"),
        Index("ix_marketplace_price", "price"),
        Index("ix_marketplace_rating", "rating"),
    )


class Order(Base):
    __tablename__ = "orders"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    buyer_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    item_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("marketplace_items.id", ondelete="CASCADE"), nullable=False)
    seller_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    status: Mapped[OrderStatus] = mapped_column(Enum(OrderStatus), default=OrderStatus.PENDING, nullable=False)
    amount: Mapped[float] = mapped_column(Float, nullable=False)
    currency: Mapped[str] = mapped_column(String(3), default="USD", nullable=False)
    platform_fee: Mapped[float] = mapped_column(Float, nullable=False)
    seller_earnings: Mapped[float] = mapped_column(Float, nullable=False)
    payment_intent_id: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    payment_method: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    metadata: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    completed_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    refunded_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    buyer: Mapped["User"] = relationship(back_populates="orders", foreign_keys=[buyer_id])
    item: Mapped["MarketplaceItem"] = relationship(back_populates="orders")
    seller: Mapped["User"] = relationship(foreign_keys=[seller_id])
    
    __table_args__ = (
        Index("ix_orders_buyer_status", "buyer_id", "status"),
        Index("ix_orders_seller_status", "seller_id", "status"),
        Index("ix_orders_item_status", "item_id", "status"),
        Index("ix_orders_created", "created_at"),
    )


class Review(Base):
    __tablename__ = "reviews"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    item_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("marketplace_items.id", ondelete="CASCADE"), nullable=False)
    order_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("orders.id", ondelete="CASCADE"), nullable=False)
    rating: Mapped[int] = mapped_column(Integer, nullable=False)
    title: Mapped[Optional[str]] = mapped_column(String(200), nullable=True)
    content: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    media_urls: Mapped[Optional[List[str]]] = mapped_column(ARRAY(String), nullable=True)
    is_verified_purchase: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_approved: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    helpful_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="reviews")
    item: Mapped["MarketplaceItem"] = relationship(back_populates="reviews")
    
    __table_args__ = (
        UniqueConstraint("user_id", "item_id", name="uq_review_user_item"),
        Index("ix_reviews_item_rating", "item_id", "rating"),
        CheckConstraint("rating >= 1 AND rating <= 5", name="check_rating_range"),
    )


class Achievement(Base):
    __tablename__ = "achievements"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    key: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    icon_url: Mapped[str] = mapped_column(String(500), nullable=False)
    category: Mapped[str] = mapped_column(String(50), nullable=False)
    requirement_type: Mapped[str] = mapped_column(String(50), nullable=False)
    requirement_value: Mapped[int] = mapped_column(Integer, nullable=False)
    reward_type: Mapped[Optional[str]] = mapped_column(String(50), nullable=True)
    reward_value: Mapped[Optional[dict]] = mapped_column(JSON, nullable=True)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_hidden: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    user_achievements: Mapped[List["UserAchievement"]] = relationship(back_populates="achievement", cascade="all, delete-orphan")
    
    __table_args__ = (
        Index("ix_achievements_category_active", "category", "is_active"),
    )


class UserAchievement(Base):
    __tablename__ = "user_achievements"
    
    id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), primary_key=True, default=uuid4)
    user_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    achievement_id: Mapped[UUID] = mapped_column(PG_UUID(as_uuid=True), ForeignKey("achievements.id", ondelete="CASCADE"), nullable=False)
    progress: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_completed: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    completed_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    claimed_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    user: Mapped["User"] = relationship(back_populates="achievements")
    achievement: Mapped["Achievement"] = relationship(back_populates="user_achievements")
    
    __table_args__ = (
        UniqueConstraint("user_id", "achievement_id", name="uq_user_achievement"),
        Index("ix_user_achievements_user_completed", "user_id", "is_completed"),
    )