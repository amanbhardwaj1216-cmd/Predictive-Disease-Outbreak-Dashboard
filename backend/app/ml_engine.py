"""
Machine Learning Engine
─────────────────────────
• Anomaly detection (sudden case spikes)
• Correlation analysis (water quality ↔ cases)
• Prediction model (rule-based + time-series heuristics)
• Data cleaning & feature engineering
"""
import numpy as np
from typing import List, Tuple, Optional
from datetime import datetime, timedelta


# ─── Data Cleaning ───────────────────────────────────────────────────────────

def clean_missing(values: List[Optional[float]], fill: str = "median") -> List[float]:
    """Replace None/NaN with median or mean."""
    clean = [v for v in values if v is not None and not np.isnan(v)]
    if not clean:
        return [0.0] * len(values)

    fill_val = float(np.median(clean)) if fill == "median" else float(np.mean(clean))
    return [v if (v is not None and not np.isnan(v)) else fill_val for v in values]


def normalize(values: List[float]) -> List[float]:
    """Min-max normalization to [0, 1]."""
    if not values:
        return []
    mn, mx = min(values), max(values)
    rng = mx - mn
    if rng == 0:
        return [0.5] * len(values)
    return [(v - mn) / rng for v in values]


# ─── Feature Engineering ─────────────────────────────────────────────────────

def compute_case_growth_rate(cases_history: List[int]) -> float:
    """
    Growth rate = (latest − previous) / previous.
    Returns 0.0 if insufficient data.
    """
    if len(cases_history) < 2:
        return 0.0
    prev = cases_history[-2] if cases_history[-2] > 0 else 1
    return (cases_history[-1] - prev) / prev


def compute_contamination_index(ph: float, turbidity: float, bacteria: float) -> float:
    """
    Composite contamination index (0–1 scale, higher = worse).
    •  pH deviation from optimal (6.5–8.5)
    •  Turbidity (NTU) normalized
    •  Bacteria (CFU/mL) normalized
    """
    # pH score: distance from ideal range [6.5, 8.5]
    if 6.5 <= ph <= 8.5:
        ph_score = 0.0
    else:
        ph_score = min(abs(ph - 7.0) / 7.0, 1.0)

    # Turbidity score: > 4 NTU is concerning, > 10 is critical
    turb_score = min(turbidity / 10.0, 1.0)

    # Bacteria score: > 100 CFU/mL is unsafe, > 500 is critical
    bact_score = min(bacteria / 500.0, 1.0)

    # Weighted composite
    index = (ph_score * 0.2) + (turb_score * 0.3) + (bact_score * 0.5)
    return round(min(index, 1.0), 4)


# ─── Anomaly Detection ──────────────────────────────────────────────────────

def detect_anomaly(cases_history: List[int], z_threshold: float = 2.0) -> Tuple[bool, float]:
    """
    Z-score-based anomaly detection on the latest data point.
    Returns (is_anomaly, z_score).
    """
    if len(cases_history) < 3:
        return False, 0.0

    arr = np.array(cases_history[:-1], dtype=float)
    mean = np.mean(arr)
    std = np.std(arr)
    if std == 0:
        return cases_history[-1] > mean, 0.0

    z = (cases_history[-1] - mean) / std
    return z > z_threshold, round(float(z), 3)


# ─── Correlation Analysis ───────────────────────────────────────────────────

def correlate_water_cases(
    contamination_indices: List[float],
    case_counts: List[int],
) -> float:
    """
    Pearson correlation between contamination index and case counts.
    Returns r in [-1, 1]. Values > 0.5 suggest strong positive link.
    """
    if len(contamination_indices) < 3 or len(case_counts) < 3:
        return 0.0

    n = min(len(contamination_indices), len(case_counts))
    x = np.array(contamination_indices[:n])
    y = np.array(case_counts[:n], dtype=float)

    if np.std(x) == 0 or np.std(y) == 0:
        return 0.0

    r = float(np.corrcoef(x, y)[0, 1])
    return round(r, 4) if not np.isnan(r) else 0.0


# ─── Prediction Model ───────────────────────────────────────────────────────

def predict_outbreak(
    cases_history: List[int],
    contamination_index: float,
    case_growth_rate: float,
) -> dict:
    """
    Rule-based prediction engine.

    Logic:
      • HIGH  → rapid case growth (> 50%) AND poor water quality (index > 0.6)
      • HIGH  → anomaly detected AND contamination index > 0.5
      • MEDIUM → moderate growth (> 20%) OR moderate contamination (> 0.4)
      • LOW   → otherwise

    Returns:
      {
        "risk_level": "Low" | "Medium" | "High",
        "probability": 0.0 – 1.0,
        "predicted_cases": int,
        "factors": [str],
        "valid_until": ISO string (48 hours from now),
      }
    """
    factors: List[str] = []
    probability = 0.0

    # Anomaly check
    is_anomaly, z_score = detect_anomaly(cases_history)
    if is_anomaly:
        factors.append(f"Anomaly detected (z={z_score})")
        probability += 0.3

    # Growth-rate signal
    if case_growth_rate > 0.5:
        factors.append(f"Rapid case growth ({case_growth_rate:.0%})")
        probability += 0.3
    elif case_growth_rate > 0.2:
        factors.append(f"Moderate case growth ({case_growth_rate:.0%})")
        probability += 0.15

    # Water quality signal
    if contamination_index > 0.6:
        factors.append(f"Poor water quality (index={contamination_index})")
        probability += 0.3
    elif contamination_index > 0.4:
        factors.append(f"Moderate water concern (index={contamination_index})")
        probability += 0.15

    # Clamp probability
    probability = round(min(probability, 0.99), 3)

    # Determine risk level
    if probability >= 0.6:
        risk_level = "High"
    elif probability >= 0.3:
        risk_level = "Medium"
    else:
        risk_level = "Low"

    if not factors:
        factors.append("No significant risk factors detected")

    # Predicted cases (simple linear projection)
    latest = cases_history[-1] if cases_history else 0
    predicted = int(latest * (1 + max(case_growth_rate, 0)))

    return {
        "risk_level": risk_level,
        "probability": probability,
        "predicted_cases": predicted,
        "factors": factors,
        "valid_until": (datetime.utcnow() + timedelta(hours=48)).isoformat(),
    }
