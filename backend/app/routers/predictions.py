"""
Predictions router — run and retrieve 48-hour outbreak predictions.
"""
from fastapi import APIRouter, Depends, HTTPException, status
from typing import List
from datetime import datetime
from app.config import get_supabase_admin
from app.auth_middleware import get_current_user
from app.models import PredictionRequest, PredictionResponse
from app.ml_engine import (
    compute_case_growth_rate,
    compute_contamination_index,
    predict_outbreak,
)

router = APIRouter()


@router.post("/predict", response_model=PredictionResponse, status_code=status.HTTP_201_CREATED)
async def run_prediction(req: PredictionRequest, user: dict = Depends(get_current_user)):
    """Run a 48-hour outbreak prediction based on current data."""
    try:
        sb = get_supabase_admin()

        # Gather hospital data (last 14 entries, or filtered by location)
        query = sb.table("hospital_data").select("*").order("date", desc=True).limit(30)
        if req.location_name:
            query = query.eq("location_name", req.location_name)
        hosp_result = query.execute()
        hospital_rows = hosp_result.data or []

        # Gather water data
        wq = sb.table("water_quality").select("*").order("date", desc=True).limit(30)
        if req.location_name:
            wq = wq.eq("location_name", req.location_name)
        water_result = wq.execute()
        water_rows = water_result.data or []

        # Build features
        cases_list = [r.get("cases_count", 0) for r in reversed(hospital_rows)]
        growth_rate = compute_case_growth_rate(cases_list)

        if water_rows:
            avg_ph = sum(r["ph"] for r in water_rows) / len(water_rows)
            avg_turb = sum(r["turbidity"] for r in water_rows) / len(water_rows)
            avg_bact = sum(r["bacteria_level"] for r in water_rows) / len(water_rows)
            contam_idx = compute_contamination_index(avg_ph, avg_turb, avg_bact)
        else:
            contam_idx = 0.0

        # Run prediction
        pred = predict_outbreak(cases_list, contam_idx, growth_rate)

        # Persist to DB
        now = datetime.utcnow().isoformat()
        row = {
            "user_id": user["user_id"],
            "risk_level": pred["risk_level"],
            "probability": pred["probability"],
            "predicted_cases": pred["predicted_cases"],
            "prediction_time": now,
            "valid_until": pred["valid_until"],
            "location_name": req.location_name or "All Regions",
            "factors": pred["factors"],
        }
        result = sb.table("predictions").insert(row).execute()

        if not result.data:
            raise HTTPException(status_code=500, detail="Failed to save prediction")

        record = result.data[0]

        # ── Auto-alert on HIGH risk ──────────────────────────────────────
        if pred["risk_level"] == "High":
            sb.table("alerts").insert({
                "alert_type": "outbreak_prediction",
                "severity": "High",
                "message": f"⚠ HIGH outbreak risk ({pred['probability']:.0%}) predicted for "
                          f"{req.location_name or 'All Regions'}. Factors: {', '.join(pred['factors'])}",
                "location_name": req.location_name or "All Regions",
                "is_read": False,
            }).execute()

        return PredictionResponse(**record)

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("", response_model=List[PredictionResponse])
async def get_predictions(limit: int = 20, user: dict = Depends(get_current_user)):
    """Retrieve recent predictions."""
    try:
        sb = get_supabase_admin()
        result = (
            sb.table("predictions")
            .select("*")
            .order("created_at", desc=True)
            .limit(limit)
            .execute()
        )
        return [PredictionResponse(**r) for r in (result.data or [])]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
