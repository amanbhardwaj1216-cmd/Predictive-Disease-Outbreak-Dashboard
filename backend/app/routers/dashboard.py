"""
Dashboard router — aggregated metrics.
"""
from fastapi import APIRouter, Depends, HTTPException
from app.config import get_supabase_admin
from app.auth_middleware import get_current_user
from app.models import DashboardResponse, WaterQualitySummary, RiskLevel
from app.ml_engine import compute_case_growth_rate, compute_contamination_index

router = APIRouter()


@router.get("", response_model=DashboardResponse)
async def get_dashboard(user: dict = Depends(get_current_user)):
    """Returns aggregated dashboard metrics."""
    try:
        sb = get_supabase_admin()

        # Fetch recent hospital data
        hosp = sb.table("hospital_data").select("*").order("date", desc=True).limit(100).execute()
        hospital_rows = hosp.data or []

        # Fetch recent water data
        water = sb.table("water_quality").select("*").order("date", desc=True).limit(100).execute()
        water_rows = water.data or []

        # Fetch recent alerts
        alerts_res = sb.table("alerts").select("id").eq("is_read", False).execute()
        recent_alerts = len(alerts_res.data or [])

        # ── Compute metrics ─────────────────────────────────────────────
        total_cases = sum(r.get("cases_count", 0) for r in hospital_rows)

        # Water quality summary
        if water_rows:
            avg_ph = sum(r["ph"] for r in water_rows) / len(water_rows)
            avg_turb = sum(r["turbidity"] for r in water_rows) / len(water_rows)
            avg_bact = sum(r["bacteria_level"] for r in water_rows) / len(water_rows)
        else:
            avg_ph, avg_turb, avg_bact = 7.0, 0.0, 0.0

        # Contamination index (latest average)
        contam_index = compute_contamination_index(avg_ph, avg_turb, avg_bact)

        # Water status
        if contam_index > 0.6:
            water_status = "Poor"
        elif contam_index > 0.3:
            water_status = "Moderate"
        else:
            water_status = "Good"

        # Case growth rate
        cases_list = [r.get("cases_count", 0) for r in reversed(hospital_rows[:14])]
        growth = compute_case_growth_rate(cases_list) if len(cases_list) >= 2 else 0.0

        # Overall risk
        if contam_index > 0.6 and growth > 0.3:
            risk = RiskLevel.HIGH
        elif contam_index > 0.4 or growth > 0.2:
            risk = RiskLevel.MEDIUM
        else:
            risk = RiskLevel.LOW

        # Hotspots (unique locations with high contamination or cases)
        locations_seen: set = set()
        hotspot_count = 0
        for r in hospital_rows:
            loc = r.get("location_name", "")
            if loc not in locations_seen and r.get("cases_count", 0) > 10:
                hotspot_count += 1
            locations_seen.add(loc)

        return DashboardResponse(
            total_cases=total_cases,
            water_quality=WaterQualitySummary(
                avg_ph=round(avg_ph, 2),
                avg_turbidity=round(avg_turb, 2),
                avg_bacteria=round(avg_bact, 2),
                status=water_status,
            ),
            risk_level=risk,
            recent_alerts=recent_alerts,
            hotspot_count=hotspot_count,
            case_growth_rate=round(growth, 4),
            contamination_index=contam_index,
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
