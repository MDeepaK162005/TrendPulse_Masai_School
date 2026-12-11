# Python Foundations Module

This module loads, cleans, explores, and classifies synthetic trending video data for the US, GB, and IN using core Python. Only `pd.read_csv()` and `df.to_dict("records")` are used from Pandas.

## Files

- `data/` - Contains `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, and `categories.csv` (synthetic data generated with seed `42`).
- `python_foundations.ipynb` - Executed notebook covering Tasks 1 to 8.
- `requirements.txt` - Python dependencies (`pandas`, `ipykernel`, `nbconvert`, `nbformat`).

## How to Run

```bash
pip install -r requirements.txt
python -m nbconvert --to notebook --execute --inplace python_foundations.ipynb
```

## Cleaning Decisions

- `likes` (12 blank cells total across all countries) and `comment_count` (36 blank cells total) were substituted with `0` rather than dropping the rows, preserving the rest of the trending snapshot.
- `description` (1,624 blank cells total) was replaced with `""`.
- `views`, `dislikes`, `category_id`, `trending_date` (`yy.dd.mm`), and `publish_time` (ISO 8601) had `0` parse failures, so `0` rows were dropped (`46,230` records kept: `16,080` US, `15,075` GB, `15,075` IN).

## Key Findings (Synthetic Dataset)

- **Unique videos**: `5,068` (US), `4,113` (GB), `5,878` (IN). `20` videos trended in all three countries, `134` trended in both US and GB, and single-country exclusives were `4,834` (US), `3,873` (GB), and `5,652` (IN).
- **Top categories**: Entertainment (`12,332` rows, `26.68%`) and Music (`10,363` rows, `22.42%`) lead overall.
- **Engagement labels**: `Steady Performer` (`27,702`, `59.92%`), `Viral Hit` (`8,846`, `19.13%`), `Low Engagement` (`8,544`, `18.48%`), `Unrated` (`636`, `1.38%`), and `Divisive` (`502`, `1.09%`).
