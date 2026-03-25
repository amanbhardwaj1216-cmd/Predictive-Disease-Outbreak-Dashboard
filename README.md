# Predictive Disease Outbreak Dashboard

AI-powered full-stack system that predicts disease outbreaks 48 hours in advance by correlating hospital case data with water quality metrics.

## 🏗 Architecture

```
User → Flutter App → FastAPI Backend → Supabase → ML Engine → Response → UI
```

| Layer      | Technology       | Purpose                                    |
|------------|------------------|--------------------------------------------|
| Frontend   | Flutter (Dart)   | Mobile-first UI with 6 screens             |
| Backend    | FastAPI (Python) | REST APIs, data processing, ML pipeline    |
| Database   | Supabase         | PostgreSQL + Auth + RLS                    |
| ML Engine  | NumPy / SciPy    | Anomaly detection, correlation, prediction |

## 📱 Screens

1. **Splash** — animated launch screen with auth check
2. **Login / Signup** — Supabase Auth with JWT tokens
3. **Dashboard** — total cases, water quality, risk level, growth rate
4. **Map** — geospatial hotspots with color-coded risk markers
5. **Data Input** — tabbed forms for hospital & water quality data
6. **Predictions** — 48-hour outbreak prediction with probability gauge
7. **Alerts** — system-generated alerts with unread tracking

## 🚀 Setup

### 1. Supabase Setup

1. Create a project at [supabase.com](https://supabase.com)
2. Go to **SQL Editor** → paste and run `database/schema.sql`
3. Copy your project URL, anon key, service-role key, and JWT secret

### 2. Backend Setup

```bash
cd backend
python -m venv venv
venv\Scripts\activate          # Windows
# source venv/bin/activate     # macOS/Linux

pip install -r requirements.txt

# Create .env from template
copy .env.example .env         # Windows
# cp .env.example .env         # macOS/Linux

# Edit .env with your Supabase credentials

# Run the server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

API docs will be live at: `http://localhost:8000/docs`

### 3. Frontend Setup

```bash
cd frontend

# Install Flutter if not already: https://docs.flutter.dev/get-started/install

flutter pub get
flutter run
```

> **API URL**: Update `lib/config/api_config.dart` with your backend URL.
> - Android emulator: `http://10.0.2.2:8000/api`
> - iOS simulator: `http://localhost:8000/api`
> - Physical device: use your machine's local IP

## ⚙ API Endpoints

| Method | Endpoint             | Description                |
|--------|----------------------|----------------------------|
| POST   | `/api/auth/signup`   | Register new user          |
| POST   | `/api/auth/login`    | Login & get JWT            |
| POST   | `/api/data/hospital-data` | Submit hospital cases |
| POST   | `/api/data/water-data`    | Submit water quality  |
| GET    | `/api/dashboard`     | Aggregated dashboard data  |
| POST   | `/api/predictions/predict` | Run 48h prediction  |
| GET    | `/api/predictions`   | Prediction history         |
| GET    | `/api/alerts`        | System alerts              |

## 🤖 ML Pipeline

### Data Processing
- Missing value imputation (median fill)
- Min-max normalization
- Derived features: **case growth rate**, **contamination index**

### Models
1. **Anomaly Detection** — Z-score based spike detection on case counts
2. **Correlation Analysis** — Pearson correlation between water contamination and cases
3. **Prediction Engine** — Rule-based with probability scoring:

```
IF (cases increase > 50% AND contamination index > 0.6) → HIGH risk
IF (growth > 20% OR contamination > 0.4)                → MEDIUM risk
ELSE                                                     → LOW risk
```

### Alert Triggers
- HIGH risk predictions automatically generate alerts
- Alerts stored in DB and pushed to the frontend

## 🗄 Database Schema

| Table          | Key Columns                                          |
|----------------|------------------------------------------------------|
| `users`        | id, email, full_name, role                           |
| `hospital_data`| cases_count, symptoms, location, date                |
| `water_quality`| ph, turbidity, bacteria_level, location, date        |
| `predictions`  | risk_level, probability, predicted_cases, factors    |
| `alerts`       | alert_type, severity, message, is_read               |

All tables have **Row Level Security (RLS)** enabled.

## 📂 Project Structure

```
Predection diseases outbreak dashboard/
├── backend/
│   ├── app/
│   │   ├── main.py              # FastAPI app entry
│   │   ├── config.py            # Supabase config
│   │   ├── models.py            # Pydantic schemas
│   │   ├── auth_middleware.py   # JWT verification
│   │   ├── ml_engine.py        # ML pipeline
│   │   └── routers/
│   │       ├── auth.py          # Signup/Login
│   │       ├── data.py          # Hospital/Water CRUD
│   │       ├── dashboard.py     # Dashboard metrics
│   │       ├── predictions.py   # Prediction endpoints
│   │       └── alerts.py        # Alert endpoints
│   ├── requirements.txt
│   └── .env.example
├── frontend/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── config/api_config.dart
│   │   ├── theme/app_theme.dart
│   │   ├── services/api_service.dart
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   ├── dashboard_provider.dart
│   │   │   ├── data_provider.dart
│   │   │   ├── prediction_provider.dart
│   │   │   └── alert_provider.dart
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   ├── auth/login_screen.dart
│   │   │   ├── auth/signup_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── dashboard_screen.dart
│   │   │   ├── map_screen.dart
│   │   │   ├── data_input_screen.dart
│   │   │   ├── prediction_screen.dart
│   │   │   └── alerts_screen.dart
│   │   └── widgets/
│   │       ├── glass_card.dart
│   │       ├── stat_card.dart
│   │       └── risk_badge.dart
│   └── pubspec.yaml
└── database/
    └── schema.sql
```
