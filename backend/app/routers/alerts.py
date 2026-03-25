"""
Alerts router — fetch and manage system alerts.
"""
from fastapi import APIRouter, Depends, HTTPException
from typing import List
from app.config import get_supabase_admin
from app.auth_middleware import get_current_user
from app.models import AlertResponse

router = APIRouter()


@router.get("", response_model=List[AlertResponse])
async def get_alerts(
    unread_only: bool = False,
    limit: int = 50,
    user: dict = Depends(get_current_user),
):
    """Retrieve system-generated alerts."""
    try:
        sb = get_supabase_admin()
        query = sb.table("alerts").select("*").order("created_at", desc=True).limit(limit)
        if unread_only:
            query = query.eq("is_read", False)
        result = query.execute()
        return [AlertResponse(**r) for r in (result.data or [])]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/{alert_id}/read")
async def mark_alert_read(alert_id: str, user: dict = Depends(get_current_user)):
    """Mark a single alert as read."""
    try:
        sb = get_supabase_admin()
        result = sb.table("alerts").update({"is_read": True}).eq("id", alert_id).execute()
        if not result.data:
            raise HTTPException(status_code=404, detail="Alert not found")
        return {"status": "ok", "alert_id": alert_id}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/read-all")
async def mark_all_read(user: dict = Depends(get_current_user)):
    """Mark all alerts as read."""
    try:
        sb = get_supabase_admin()
        sb.table("alerts").update({"is_read": True}).eq("is_read", False).execute()
        return {"status": "ok", "message": "All alerts marked as read"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
