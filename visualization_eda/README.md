# Visualization, EDA & Business Thinking Module

This module profiles, visualizes, and interprets the synthetic TrendPulse dataset (`USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`, `SEED = 42`). It reads only from `data/`.

## Files

- `data/` - Input CSVs (`USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, `categories.csv`).
- `charts/` - Saved PNG and interactive HTML charts (`01` through `10`).
- `visualization_eda.ipynb` - Executed notebook covering Tasks 1 to 10.
- `requirements.txt` - Python dependencies (`numpy`, `pandas`, `matplotlib`, `seaborn`, `plotly`, `kaleido`, `ipykernel`, `nbconvert`, `nbformat`).

## How to Run

```bash
pip install -r requirements.txt
python -m nbconvert --to notebook --execute --inplace visualization_eda.ipynb
```

## Chart Interpretations

1. **Category Counts (`charts/01_category_counts.png`)**: Entertainment (`12,332` rows) and Music (`10,363` rows) account for nearly half (`49.3%`) of all trending appearances across US, GB, and IN. A horizontal bar chart fits discrete category counts while keeping long labels readable.
2. **Log-Scaled Views Histogram (`charts/02_log_views_hist.png`)**: `log1p(views)` is roughly bell-shaped around a median of `12.67` (`318,389` views), showing that raw views are heavily right-skewed and medians should be paired with means. A histogram fits a single continuous distribution.
3. **Views vs Likes Scatter (`charts/03_views_vs_likes_scatter.png`)**: Views and likes scale together linearly on log-log axes, while `ratings_disabled` rows (`544`) form a flat band at `likes = 0`. A scatter plot shows joint relationships and outliers between two continuous variables.
4. **Daily Average Views Line (`charts/04_daily_avg_views_line.png`)**: Daily row counts per country are near-constant in this synthetic dataset, so average daily views better reveal viral spikes over the 80-day window (`2017-11-14` to `2018-02-01`), with US and GB spiking higher than IN. A line chart fits chronological trends.
5. **Views by Category Box Plot (`charts/05_views_by_category_box.png`)**: Median `log1p(views)` is highest in Music and Movies and lower in News & Politics and Education, with upper outliers in every category. A box plot compares medians, spread, and outliers across categories.
6. **Interactive Views vs Likes (`charts/06_plotly_views_vs_likes.html` / `.png`)**: Sampling `3,000` points (`SEED = 42`) lets analysts hover over outlier titles in Music and Entertainment at the top right (`10M+` views). An interactive scatter plot supports two continuous variables, category color, and title inspection on hover.
7. **Interactive Category x Country Bar (`charts/07_plotly_avg_views_category_country.html` / `.png`)**: US and GB lead IN in average views across major categories, showing that regional view benchmarks are needed. A grouped bar chart compares a numeric metric across two categorical dimensions.
8. **Correlation Heatmap (`charts/08_correlation_heatmap.png`)**: The two strongest off-diagonal correlations are `views` vs `likes` (`r = 0.921`) and `views` vs `comment_count` (`r = 0.916`). Correlation does not prove that likes cause views because both are driven by underlying video popularity and platform exposure. A heatmap summarizes all pairwise correlations in one grid.
9. **Retention Curve (`charts/09_retention_curve.png`)**: Tracks eligible video survival from Day 1 to Day 7 across countries. A line chart with markers compares declining retention percentages across ordered day checkpoints.
10. **Cohort Peak Views (`charts/10_cohort_peak_views.png`)**: Monthly cohorts `2017-11` (`1.07M`), `2017-12` (`1.03M`), and `2018-01` (`0.82M`) are comparable, while `2018-02` (`0.35M`, `n=66`) drops because `2018-02-01` is the final dataset date. A bar chart with sample counts highlights boundary-coverage effects.

## Distributions & Outliers

- `views`: mean `1,179,665.2`, median `318,389.0`, mode `16,000` -> right-skewed (`mean > median > mode`). IQR outliers: `5,079` (`11.04%`).
- `likes`: mean `45,838.7`, median `10,204.0`, mode `0` -> right-skewed (`mean > median > mode`). IQR outliers: `5,263` (`11.44%`).
- **Decision**: Keep outliers because upper-tail rows represent genuine viral hits rather than measurement errors.

## Funnel Analysis (Unique `(country, video_id)` = `15,059`)

| Stage | Videos | % of Total | Step Conversion % |
|---|---:|---:|---:|
| 1. All Trending Videos | 15,059 | 100.00% | 100.00% |
| 2. Above Median Peak Views (`>263,545`) | 7,529 | 50.00% | 50.00% |
| 3. Above 90th Pct Peak Views (`>1,628,287`) | 1,506 | 10.00% | 20.00% |
| 4. Top 10% Views + 1,000+ Comments | 1,475 | 9.79% | 97.94% |

The largest drop-off is Stage 2 to Stage 3 (`80.00%` loss), showing that reaching the top-10% viral view tier is the primary bottleneck, after which `97.94%` of videos already exceed `1,000` comments.

## Retention Results (Day 1 to Day 7)

Videos whose `first_date` is within `d - 1` days of `2018-02-01` are excluded from Day `d` eligibility (right-censoring).

- **Overall**: Day 1 `100.00%` (`15,059`), Day 2 `63.21%` (`14,993`), Day 3 `42.03%` (`14,933`), Day 5 `19.56%` (`14,805`), Day 7 `10.05%` (`14,542`).
- **Country comparison (Day-7 eligible)**: GB (`n=4,053`) retains `70.15%` at Day 2 and `14.43%` at Day 7; US (`n=4,694`) retains `65.89%` at Day 2 and `11.65%` at Day 7; IN (`n=5,795`) turns over fastest at `57.72%` Day 2 and `5.69%` Day 7.

## Content Strategy Briefing

Entertainment (`12,332` records, `26.8%` of clean rows) and Music (`10,363` records, `22.5%`) dominate trending slots across the dataset, while median time to trend is `3.0` days (`5.09` days on average) after publishing. Across `15,059` unique `(country, video_id)` videos, only `10.05%` of eligible videos remain trending through Day 7 and `36.79%` fall off after Day 1, showing that sustained multi-day trending is rare. Persistent videos are concentrated in high-reach tiers: crossing the 90th-percentile peak view mark (`1.63M` views) is the primary funnel bottleneck (`80.0%` drop from Stage 2 to Stage 3), after which `97.94%` also generate `1,000+` comments. Cross-country differences are clear in retention and scale: GB retains `14.43%` of videos at Day 7 and US retains `11.65%`, whereas IN turns over much faster at `5.69%` Day-7 retention and lower average views in major categories. To maximize impact, the content team should prioritize fast-turnaround promotion within the first 72 hours of publishing and tailor view targets by country rather than using a single global benchmark. **Data limitation:** This analysis only observes synthetic videos that made the trending list within a fixed 80-day window (`2017-11-14` to `2018-02-01`), so we cannot compare against non-trending videos or measure survival past the final snapshot date.
