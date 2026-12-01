
"""Feature 1 forecasting wrapper.

This file acts as a thin facade over the shared reusable pipeline in
`backend/Tools/feature1_forecast_pipeline.py`.

It also re-exports the backward-compatible forecasting utilities used
by `main.py`.
"""

from Tools.feature1_forecast_pipeline import (
    run_feature1_forecast_pipeline,
    load_sample_data,
    load_prophet_historical,
    run_prophet_forecast,
    run_slider_forecast,
    project_forward,
)


# Main reusable forecasting pipeline
main_forecasting_pipeline = run_feature1_forecast_pipeline


__all__ = [
    "run_feature1_forecast_pipeline",
    "main_forecasting_pipeline",
    "load_sample_data",
    "load_prophet_historical",
    "run_prophet_forecast",
    "run_slider_forecast",
    "project_forward",
]


if __name__ == "__main__":
    run_feature1_forecast_pipeline(
        company_id="CMP_002",
        test_size=0.2
    )
