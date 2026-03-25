"""
Predictive Disease Outbreak Dashboard — FastAPI Backend
"""
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import auth, data, predictions, alerts, dashboard

app = FastAPI(
    title="Predictive Disease Outbreak Dashboard",
    description="AI-powered disease outbreak prediction and early warning system",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, prefix="/api/auth", tags=["Authentication"])
app.include_router(data.router, prefix="/api/data", tags=["Data"])
app.include_router(dashboard.router, prefix="/api/dashboard", tags=["Dashboard"])
app.include_router(predictions.router, prefix="/api/predictions", tags=["Predictions"])
app.include_router(alerts.router, prefix="/api/alerts", tags=["Alerts"])


@app.get("/", tags=["Health"])
async def health_check():
    return {"status": "healthy", "service": "Disease Outbreak Prediction API"}
