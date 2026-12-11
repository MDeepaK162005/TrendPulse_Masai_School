# NumPy & Pandas Data Wrangling Module

This module performs vectorized NumPy feature engineering, DataFrame cleaning, category joins, grouped aggregations, time-to-trend analysis, and table combinations on the synthetic TrendPulse dataset (`SEED = 42`). It reads only from `data/`.

## Files

- `data/` - Contains `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, and `categories.csv`.
- `numpy_pandas.ipynb` - Executed notebook covering Tasks 1 to 10.
- `requirements.txt` - Python dependencies (`numpy`, `pandas`, `ipykernel`, `nbconvert`, `nbformat`).

## How to Run

```bash
pip install -r requirements.txt
python -m nbconvert --to notebook --execute --inplace numpy_pandas.ipynb
```

## Engagement Score Weights & Rationale

The composite `engagement_score` is computed without Python loops over min-max normalized arrays:

```text
engagement_score = 0.40 * norm_views + 0.35 * norm_likes + 0.25 * norm_comments
```

- `0.40 * norm_views`: Reach is the primary signal of how widely a video trended.
- `0.35 * norm_likes`: Likes capture direct positive viewer approval.
- `0.25 * norm_comments`: Comments reflect deeper discussion, weighted slightly lower because comments are disabled more often (`1,048` rows) than ratings (`544` rows).

## Data-Quality Issues & Cleaning Decisions

- **Missing values**:
  - `likes` (`12` rows, `0.026%`) and `comment_count` (`36` rows, `0.078%`) were filled with `0` and cast to `int64` so valid view and date observations are preserved.
  - `description` (`1,624` rows, `3.513%`) was filled with `""`.
  - Core identifier, date, and view columns had `0` nulls (`0` rows dropped by `dropna()`).
- **Duplicates**: Defined as rows sharing `(video_id, trending_date, country)`. Removed `230` duplicate rows, leaving `46,000` clean records.
- **Date formats**: Parsed `trending_date` (`%y.%d.%m`) and `publish_time` (ISO 8601 UTC) with `0` parse failures.
- **Flagged rows**: Kept `video_error_or_removed` (`92` rows), `ratings_disabled` (`544` rows), and `comments_disabled` (`1,048` rows) with explicit `bool` flags so downstream filtering can handle them transparently.
- **Category merge**: Left-merged `categories.csv` on `category_id` (`46,000` rows before and after, `0` unmapped categories).
