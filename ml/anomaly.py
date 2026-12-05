"""Simple explainable anomaly score baseline; not a medical classifier."""
from dataclasses import dataclass

@dataclass
class Reading:
    heart_rate_bpm: float | None
    object_temp_c: float | None
    signal_quality: str = "GOOD"

def score_reading(r: Reading) -> tuple[bool, list[str]]:
    reasons: list[str] = []
    if r.signal_quality != "GOOD":
        return False, ["POOR_SIGNAL_QUALITY"]
    if r.heart_rate_bpm is not None:
        if r.heart_rate_bpm > 120:
            reasons.append("HEART_RATE_HIGH")
        elif r.heart_rate_bpm < 45:
            reasons.append("HEART_RATE_LOW")
    if r.object_temp_c is not None and r.object_temp_c >= 38:
        reasons.append("OBJECT_TEMP_HIGH")
    return bool(reasons), reasons
