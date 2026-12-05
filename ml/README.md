# TinyML development

The current `anomaly.py` is a transparent threshold baseline used to exercise data flow and tests. It is **not a trained ML model** and is not evidence of clinical detection performance.

For a defensible TinyML model:
1. Collect consented, representative, de-identified recordings.
2. Include sensor-quality labels and motion/no-contact examples.
3. Split train/validation/test by person and session, not random adjacent rows.
4. Define target events with qualified domain input.
5. Compare a threshold baseline against candidate models.
6. Report sensitivity, specificity, precision, false alarms per worker-hour and confidence intervals.
7. Quantize only after a model demonstrates useful held-out performance.
8. Profile latency, RAM, flash and energy on the target MCU.

Dataset CSV schema: `session_id,timestamp_ms,heart_rate_bpm,object_temp_c,ir_raw,signal_quality,label`
Do not infer arrhythmia or disease labels from this sensor alone.
