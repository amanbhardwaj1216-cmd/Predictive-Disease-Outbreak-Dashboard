"""
Data router — hospital data & water quality ingestion.
"""
from fastapi import APIRouter, Depends, HTTPException, status
from typing import List
from app.config import get_supabase_admin
from app.auth_middleware import get_current_user
from app.models import (
    HospitalDataCreate, HospitalDataResponse,
    WaterDataCreate, WaterDataResponse,
)

router = APIRouter()


# ─── Hospital Data ───────────────────────────────────────────────────────────

@router.post("/hospital-data", response_model=HospitalDataResponse, status_code=status.HTTP_201_CREATED)
async def add_hospital_data(data: HospitalDataCreate, user: dict = Depends(get_current_user)):
    """Submit hospital case data."""
    try:
        sb = get_supabase_admin()
        row = {
            "user_id": user["user_id"],
            "cases_count": data.cases_count,
            "symptoms": data.symptoms,
            "location_lat": data.location_lat,
            "location_lng": data.location_lng,
            "location_name": data.location_name,
            "date": data.date.isoformat(),
        }
        result = sb.table("hospital_data").insert(row).execute()

        if not result.data:
            raise HTTPException(status_code=500, detail="Failed to insert hospital data")

        record = result.data[0]
        return HospitalDataResponse(**record)

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/hospital-data", response_model=List[HospitalDataResponse])
async def get_hospital_data(
    limit: int = 50,
    user: dict = Depends(get_current_user),
):
    """Retrieve recent hospital data entries."""
    try:
        sb = get_supabase_admin()
        result = (
            sb.table("hospital_data")
            .select("*")
            .order("date", desc=True)
            .limit(limit)
            .execute()
        )
        return [HospitalDataResponse(**r) for r in (result.data or [])]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ─── Water Quality Data ─────────────────────────────────────────────────────

@router.post("/water-data", response_model=WaterDataResponse, status_code=status.HTTP_201_CREATED)
async def add_water_data(data: WaterDataCreate, user: dict = Depends(get_current_user)):
    """Submit water quality data."""
    try:
        sb = get_supabase_admin()
        row = {
            "user_id": user["user_id"],
            "ph": data.ph,
            "turbidity": data.turbidity,
            "bacteria_level": data.bacteria_level,
            "location_lat": data.location_lat,
            "location_lng": data.location_lng,
            "location_name": data.location_name,
            "date": data.date.isoformat(),
        }
        result = sb.table("water_quality").insert(row).execute()

        if not result.data:
            raise HTTPException(status_code=500, detail="Failed to insert water data")

        record = result.data[0]
        return WaterDataResponse(**record)

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/water-data", response_model=List[WaterDataResponse])
async def get_water_data(
    limit: int = 50,
    user: dict = Depends(get_current_user),
):
    """Retrieve recent water quality entries."""
    try:
        sb = get_supabase_admin()
        result = (
            sb.table("water_quality")
            .select("*")
            .order("date", desc=True)
            .limit(limit)
            .execute()
        )
        return [WaterDataResponse(**r) for r in (result.data or [])]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
