import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ml"))
import unittest
from anomaly import Reading, score_reading

class TestAnomaly(unittest.TestCase):
    def test_normal_reading(self):
        alert, reasons = score_reading(Reading(76, 33.2, "GOOD"))
        self.assertFalse(alert)
        self.assertEqual(reasons, [])

    def test_high_hr(self):
        alert, reasons = score_reading(Reading(130, 33.2, "GOOD"))
        self.assertTrue(alert)
        self.assertIn("HEART_RATE_HIGH", reasons)

    def test_high_object_temp(self):
        alert, reasons = score_reading(Reading(76, 39.0, "GOOD"))
        self.assertTrue(alert)
        self.assertIn("OBJECT_TEMP_HIGH", reasons)

    def test_bad_signal_suppresses_alert(self):
        alert, reasons = score_reading(Reading(130, 39.0, "POOR"))
        self.assertFalse(alert)
        self.assertEqual(reasons, ["POOR_SIGNAL_QUALITY"])

if __name__ == "__main__":
    unittest.main()
