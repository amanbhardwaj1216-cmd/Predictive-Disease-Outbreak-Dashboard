"""
Authentication router — signup & login via Supabase Auth.
"""
from fastapi import APIRouter, HTTPException, status
from app.config import get_supabase_client
from app.models import SignUpRequest, LoginRequest, AuthResponse

router = APIRouter()


@router.post("/signup", response_model=AuthResponse, status_code=status.HTTP_201_CREATED)
async def signup(req: SignUpRequest):
    """Register a new user with Supabase Auth."""
    try:
        sb = get_supabase_client()
        result = sb.auth.sign_up({
            "email": req.email,
            "password": req.password,
            "options": {
                "data": {
                    "full_name": req.full_name or "",
                    "role": req.role or "viewer",
                }
            },
        })

        if not result.user:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Signup failed — user may already exist",
            )

        # Insert user profile into the users table
        sb_admin = __import__("app.config", fromlist=["get_supabase_admin"]).get_supabase_admin()
        sb_admin.table("users").insert({
            "id": result.user.id,
            "email": req.email,
            "full_name": req.full_name or "",
            "role": req.role or "viewer",
        }).execute()

        return AuthResponse(
            access_token=result.session.access_token if result.session else "",
            user_id=result.user.id,
            email=req.email,
        )

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Signup error: {str(e)}",
        )


@router.post("/login", response_model=AuthResponse)
async def login(req: LoginRequest):
    """Authenticate and return a JWT session token."""
    try:
        sb = get_supabase_client()
        result = sb.auth.sign_in_with_password({
            "email": req.email,
            "password": req.password,
        })

        if not result.user or not result.session:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid credentials",
            )

        return AuthResponse(
            access_token=result.session.access_token,
            user_id=result.user.id,
            email=req.email,
        )

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=f"Login failed: {str(e)}",
        )
