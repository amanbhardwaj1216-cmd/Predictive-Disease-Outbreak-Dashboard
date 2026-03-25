"""
Pydantic models for request/response validation.
"""
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


# ─── Enums ────────────────────────────────────────────────────────────────────

class RiskLevel(str, Enum):
    LOW = "Low"
    MEDIUM = "Medium"
    HIGH = "High"


# ─── Auth Models ──────────────────────────────────────────────────────────────

class SignUpRequest(BaseModel):
    email: str = Field(..., description="User email address")
    password: str = Field(..., min_length=6, description="Password (min 6 chars)")
    full_name: Optional[str] = Field(None, description="Full name")
    role: Optional[str] = Field("viewer", description="User role")


class LoginRequest(BaseModel):
    email: str
    password: str


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    email: str


# ─── Hospital Data Models ────────────────────────────────────────────────────

class HospitalDataCreate(BaseModel):
    cases_count: int = Field(..., ge=0, description="Number of reported cases")
    symptoms: str = Field(..., description="Comma-separated symptoms list")
    location_lat: float = Field(..., ge=-90, le=90)
    location_lng: float = Field(..., ge=-180, le=180)
    location_name: str = Field(..., description="Location name / area")
    date: datetime = Field(default_factory=datetime.utcnow)


class HospitalDataResponse(BaseModel):
    id: str
    user_id: str
    cases_count: int
    symptoms: str
    location_lat: float
    location_lng: float
    location_name: str
    date: str
    created_at: str


# ─── Water Quality Models ────────────────────────────────────────────────────

class WaterDataCreate(BaseModel):
    ph: float = Field(..., ge=0, le=14, description="Water pH level (0-14)")
    turbidity: float = Field(..., ge=0, description="Turbidity in NTU")
    bacteria_level: float = Field(..., ge=0, description="Bacteria count (CFU/mL)")
    location_lat: float = Field(..., ge=-90, le=90)
    location_lng: float = Field(..., ge=-180, le=180)
    location_name: str = Field(..., description="Sampling location name")
    date: datetime = Field(default_factory=datetime.utcnow)


class WaterDataResponse(BaseModel):
    id: str
    user_id: str
    ph: float
    turbidity: float
    bacteria_level: float
    location_lat: float
    location_lng: float
    location_name: str
    date: str
    created_at: str


# ─── Dashboard Models ────────────────────────────────────────────────────────

class WaterQualitySummary(BaseModel):
    avg_ph: float
    avg_turbidity: float
    avg_bacteria: float
    status: str


class DashboardResponse(BaseModel):
    total_cases: int
    water_quality: WaterQualitySummary
    risk_level: RiskLevel
    recent_alerts: int
    hotspot_count: int
    case_growth_rate: float
    contamination_index: float


# ─── Prediction Models ───────────────────────────────────────────────────────

class PredictionRequest(BaseModel):
    location_lat: Optional[float] = None
    location_lng: Optional[float] = None
    location_name: Optional[str] = None


class PredictionResponse(BaseModel):
    id: str
    risk_level: RiskLevel
    probability: float = Field(..., ge=0, le=1)
    predicted_cases: int
    prediction_time: str
    valid_until: str
    location_name: Optional[str]
    factors: List[str]
    created_at: str


# ─── Alert Models ────────────────────────────────────────────────────────────

class AlertResponse(BaseModel):
    id: str
    alert_type: str
    severity: RiskLevel
    message: str
    location_name: Optional[str]
    is_read: bool
    created_at: str


# ─── Hotspot Model ───────────────────────────────────────────────────────────

class HotspotResponse(BaseModel):
    location_lat: float
    location_lng: float
    location_name: str
    risk_level: RiskLevel
    cases_count: int
    contamination_index: float
