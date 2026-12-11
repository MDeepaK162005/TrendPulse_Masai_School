# SQL and Spreadsheet Analysis Module

This module normalizes the synthetic TrendPulse dataset (`SEED = 42`) into three relational CSV tables, loads them into SQLite (`trendpulse.db`), runs 10 analytical SQL queries, builds a formula-driven Excel workbook (`trendpulse_summary.xlsx`), and cross-checks metrics between SQL and Excel.

## Tools Used

- Python `3.13.15`
- `sqlite3` (`3.50.4`) for relational schema, foreign-key enforcement, and SQL queries
- `pandas` for CSV preparation and query verification
- `openpyxl` (`3.1.5`) for generating `trendpulse_summary.xlsx` with live Excel formulas, AutoFilter, conditional formatting, and named ranges

## Files

- `data/` - Cleaned relational CSVs: `categories.csv` (`17` rows), `videos.csv` (`14,699` rows), `trending_records.csv` (`46,000` rows).
- `schema_and_queries.sql` - DDL (`DROP TABLE IF EXISTS`, `CREATE TABLE` with PK/FK/`CHECK` constraints, plus MySQL database setup notes) and 10 analytical queries.
- `build_and_verify.ipynb` - Executed notebook that builds `trendpulse.db`, runs all 10 SQL queries, generates `trendpulse_summary.xlsx`, and cross-checks SQL vs Excel.
- `trendpulse_summary.xlsx` - Formula-driven Excel workbook.
- `requirements.txt` - Python dependencies.

## How to Run

1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
2. Run `build_and_verify.ipynb` top-to-bottom (creates `trendpulse.db` from `schema_and_queries.sql` + `data/*.csv`, executes Queries 1 to 10 in order, and builds `trendpulse_summary.xlsx`):
   ```bash
   python -m nbconvert --to notebook --execute --inplace build_and_verify.ipynb
   ```
   If running `schema_and_queries.sql` directly in SQLite or MySQL: execute the `DROP TABLE` / `CREATE TABLE` DDL block first, import `categories.csv`, then `videos.csv`, then `trending_records.csv` (respecting foreign-key order), and then run Queries 1 to 10.

## CSV Preparation & Schema Design Decisions

- **CSV Preparation**: Loaded raw `USvideos.csv`, `GBvideos.csv`, `INvideos.csv`, and `categories.csv` from `../../Datasets/`. Filled `likes` (`12` blanks) and `comment_count` (`36` blanks) with `0` and cast numeric columns to `int64`, converted `trending_date` from `yy.dd.mm` to ISO `YYYY-MM-DD`, and removed `230` duplicate `(video_id, trending_date, country)` rows (`46,000` trending records remaining). Exported `videos.csv` deduplicated to one row per unique `video_id` (`14,699` rows) and added sequential `record_id` (`1` to `46,000`) to `trending_records.csv`.
- **Schema Design**: Normalized into `categories` (parent lookup), `videos` (video metadata, FK to `categories`), and `trending_records` (daily snapshots, FK to `videos`). Added `CHECK` constraints for `country IN ('US', 'GB', 'IN')` and non-negative engagement metrics, plus `UNIQUE (video_id, country, trending_date)`.

## Excel Workbook Documentation (`trendpulse_summary.xlsx`)

- **(a) Category x Country Summary (`Category_Country_Pivot` sheet)**:
  - **Rows**: 17 sorted `category_name` values (`A4:A20`) plus `Overall` (`A21`).
  - **Columns**: `US Avg Views` (`B`), `GB Avg Views` (`C`), `IN Avg Views` (`D`), `Overall Avg Views` (`E`), `Total Records` (`F`).
  - **Values (dynamic formulas)**: Each category-country cell uses `=IFERROR(AVERAGEIFS(Trending_Records!$E$2:$E$46001,Trending_Records!$J$2:$J$46001,$A4,Trending_Records!$C$2:$C$46001,"US"),0)` (and `"GB"`, `"IN"`), overall average uses `=IFERROR(AVERAGEIF(Trending_Records!$J$2:$J$46001,$A4,Trending_Records!$E$2:$E$46001),0)`, and total records uses `=COUNTIF(Trending_Records!$J$2:$J$46001,$A4)`.
- **(b) Lookup Sheet & Formula (`categories` + `Trending_Records` column `J`)**:
  - `categories` sheet holds `category_id` (`A2:A18`) and `category_name` (`B2:B18`).
  - `Trending_Records` column `J` (`category_name`) maps `category_id` via `=VLOOKUP(I2,categories!$A$2:$B$18,2,FALSE)`.
- **(c) Headline Formulas (`Summary` sheet)**:
  - Total Trending Records: `=COUNTA(AllViews)`
  - Total Views: `=SUM(AllViews)`
  - Overall Average Views: `=AVERAGE(AllViews)`
  - Country Record Counts: `=COUNTIF(AllCountries,"US")`, `=COUNTIF(AllCountries,"GB")`, `=COUNTIF(AllCountries,"IN")`
  - Country Average Views: `=AVERAGEIF(AllCountries,"US",AllViews)`, `=AVERAGEIF(AllCountries,"GB",AllViews)`, `=AVERAGEIF(AllCountries,"IN",AllViews)`
- **(d) AutoFilter & Sorting (`Trending_Records` sheet)**:
  - `AutoFilter` is enabled on `A1:J46001`, and rows are sorted descending by `views` (`E`).
- **(e) Conditional Formatting (`Trending_Records` sheet)**:
  - Applied to `E2:E46001`: `CellIsRule` with operator `greaterThanOrEqual` and threshold `2025505` (the 90th percentile of `views`), highlighting the top 10% of records in light green (`#C6F6D5`).
- **(f) Named Ranges**:
  - `AllViews`: `Trending_Records!$E$2:$E$46001`
  - `AllCountries`: `Trending_Records!$C$2:$C$46001`
  - Used directly in `Summary` and `Category_Country_Pivot` formulas (`=SUM(AllViews)`, `=AVERAGE(AllViews)`, `=COUNTIF(AllCountries,"US")`).

## Cross-Check: SQL vs Spreadsheet

| Metric | SQLite (`trendpulse.db`) | Excel Source (`trendpulse_summary.xlsx`) | Difference |
|---|---:|---:|---:|
| US Trending Record Count | `16,000` | `16,000` | `0` (Exact match) |
| Music Average Views | `3,190,950.48` | `3,190,950.48` | `0.00` (Exact match) |

Both numbers match identically because `trendpulse.db` and `trendpulse_summary.xlsx` are built from the exact same cleaned `46,000`-row `trending_records.csv` and `14,699`-row `videos.csv`.

## SQL Queries and Verified Outputs

### Table Row Counts & FK Check
- `categories`: `17` rows
- `videos`: `14,699` rows
- `trending_records`: `46,000` rows
- `PRAGMA foreign_key_check;`: `0` violations

### Query 1: Top 10 most-viewed trending records in the US
```sql
SELECT
    tr.record_id AS id,
    tr.video_id,
    v.title AS video_title,
    v.channel_title AS channel,
    tr.trending_date,
    tr.views AS total_views,
    tr.likes AS total_likes
FROM trending_records tr
INNER JOIN videos v ON tr.video_id = v.video_id
WHERE tr.country = 'US'
ORDER BY tr.views DESC
LIMIT 10;
```
```text
   id    video_id                           video_title                channel trending_date  total_views  total_likes
11602 HPG-bd_JLxn Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    2018-01-11    129229245      5964932
10601 yd4LMLxXzWE  Rook & Vale - Football (Lyric Video) SurprisingHighlights41    2018-01-06    119711498      6795138
11402 HPG-bd_JLxn Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    2018-01-10    109129467      5037172
 6801 Nc1MUQvmyWO    Sunny Park - Cats (Official Video)    ShockingInterview30    2017-12-18     97553795      3371264
10401 yd4LMLxXzWE  Rook & Vale - Football (Lyric Video) SurprisingHighlights41    2018-01-05     97342335      5525406
11206 HPG-bd_JLxn Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    2018-01-09     90679797      4185576
 6601 Nc1MUQvmyWO    Sunny Park - Cats (Official Video)    ShockingInterview30    2017-12-17     83611280      2889439
 5401 h5eHGd1GiiS  Sunny Park - Minecraft (Lyric Video)      ShockingMystery18    2017-12-11     82623566      4064707
10202 yd4LMLxXzWE  Rook & Vale - Football (Lyric Video) SurprisingHighlights41    2018-01-04     80368655      4561935
11006 HPG-bd_JLxn Lena Ortiz - Guitar (Official Video)!      PerfectTutorial78    2018-01-08     70261074      3243094
```

### Query 2: Distinct countries in `trending_records`
```sql
SELECT DISTINCT country AS country_code
FROM trending_records
ORDER BY country_code;
```
```text
country_code
          GB
          IN
          US
```

### Query 3: Distinct categories in `categories`
```sql
SELECT DISTINCT
    category_id,
    category_name AS category
FROM categories
ORDER BY category_id;
```
```text
 category_id              category
           1      Film & Animation
           2      Autos & Vehicles
          10                 Music
          15        Pets & Animals
          17                Sports
          19       Travel & Events
          20                Gaming
          22        People & Blogs
          23                Comedy
          24         Entertainment
          25       News & Politics
          26         Howto & Style
          27             Education
          28  Science & Technology
          29 Nonprofits & Activism
          30                Movies
          43                 Shows
```

### Query 4: High-engagement records in GB (`>= 1M` views and `>= 50k` likes)
```sql
SELECT
    tr.video_id,
    v.title AS video_title,
    tr.trending_date,
    tr.views,
    tr.likes
FROM trending_records tr
INNER JOIN videos v ON tr.video_id = v.video_id
WHERE tr.country = 'GB'
  AND tr.views >= 1000000
  AND tr.likes >= 50000
ORDER BY tr.views DESC
LIMIT 10;
```
```text
   video_id                                      video_title trending_date     views    likes
RdqSDDng84n                      Lena Ortiz - Monsoon (Live)    2018-01-05 360760164 27537822
QYwpwP6y0Eb The Hollow Pines - Phones (Official Video) WATCH    2018-01-27 343297002  9581910
RdqSDDng84n                      Lena Ortiz - Monsoon (Live)    2018-01-04 286714357 21885701
QYwpwP6y0Eb The Hollow Pines - Phones (Official Video) WATCH    2018-01-26 282812154  7893691
WQEWsMmimzZ      Rook & Vale - Phones (Official Video) WATCH    2017-12-24 255362869 11413793
RdqSDDng84n                      Lena Ortiz - Monsoon (Live)    2018-01-03 236275528 18035565
QYwpwP6y0Eb The Hollow Pines - Phones (Official Video) WATCH    2018-01-25 230704137  6439282
RdqSDDng84n                      Lena Ortiz - Monsoon (Live)    2018-01-02 210747294 16086924
WQEWsMmimzZ      Rook & Vale - Phones (Official Video) WATCH    2017-12-23 200444300  8959133
QYwpwP6y0Eb The Hollow Pines - Phones (Official Video) WATCH    2018-01-24 181785943  5073905
```

### Query 5: Country-level record counts and aggregates
```sql
SELECT
    country,
    COUNT(*) AS record_count,
    ROUND(AVG(views), 2) AS avg_views,
    MAX(views) AS max_views,
    SUM(likes) AS total_likes
FROM trending_records
GROUP BY country
ORDER BY record_count DESC;
```
```text
country  record_count  avg_views  max_views  total_likes
     US         16000 1013904.38  129229245    632806436
     IN         15000  952100.76  123208090    497032012
     GB         15000 1584041.32  360760164    978742379
```

### Query 6: Categories with average views above `1,000,000`
```sql
SELECT
    c.category_name,
    COUNT(*) AS trending_appearances,
    ROUND(AVG(tr.views), 2) AS avg_views
FROM trending_records tr
INNER JOIN videos v ON tr.video_id = v.video_id
INNER JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_name
HAVING AVG(tr.views) > 1000000
ORDER BY avg_views DESC;
```
```text
category_name  trending_appearances  avg_views
        Music                 10310 3190950.48
```

### Query 7: Channels with at least 5 distinct trending videos
```sql
SELECT
    v.channel_title,
    COUNT(DISTINCT v.video_id) AS distinct_videos,
    COUNT(*) AS total_appearances,
    MAX(tr.views) AS peak_views
FROM videos v
INNER JOIN trending_records tr ON v.video_id = tr.video_id
GROUP BY v.channel_title
HAVING COUNT(DISTINCT v.video_id) >= 5
ORDER BY distinct_videos DESC, total_appearances DESC
LIMIT 15;
```
```text
        channel_title  distinct_videos  total_appearances  peak_views
   UltimateUnboxing65              524               1428    60717690
     QuietChallenge75              466               2451    56884049
     OfficialReview41              457               1577    37902491
     InsaneReaction46              321               1226    26603358
 Brand NewChallenge45              302               1172    30277219
     UltimateSpeech20              292                766     7552931
       CrazyTrailer91              283               1012    52818030
      WildHighlights7              245                682    10825748
       UltimateVlog96              234                562    16821972
SurprisingChallenge82              217                382     4830443
        CrazyRecipe67              202                601     7298708
    Brand NewSecret51              188                681     6659433
 SurprisingTutorial85              184                402     2859342
         QuietPrank55              178                309     2298292
     FinalBreakdown11              164                642     6692544
```

### Query 8 (`INNER JOIN`): Category performance summary
```sql
SELECT
    c.category_name,
    COUNT(tr.record_id) AS record_count,
    ROUND(AVG(tr.views), 2) AS avg_views,
    ROUND(AVG(tr.likes), 2) AS avg_likes
FROM trending_records tr
INNER JOIN videos v ON tr.video_id = v.video_id
INNER JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_name
ORDER BY record_count DESC;
```
```text
       category_name  record_count  avg_views  avg_likes
       Entertainment         12270  901025.65   28932.23
               Music         10310 3190950.48  134940.25
      People & Blogs          3804  551234.12   19835.41
              Comedy          3258  603475.66   28692.01
     News & Politics          2422  283794.75    3110.59
    Film & Animation          2297  577974.02   17191.44
              Gaming          2057  509664.94   20747.27
              Sports          1921  374978.16   10451.31
       Howto & Style          1825  299684.77   10216.85
           Education          1645  362716.27   12615.62
Science & Technology          1562  356350.41   11354.10
    Autos & Vehicles          1007  279692.67    8705.55
      Pets & Animals           913  349748.60   13918.43
     Travel & Events           709  229117.71    7096.78
```

### Query 9 (`LEFT JOIN`): Lookup coverage for all categories
```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(v.video_id) AS unique_video_count
FROM categories c
LEFT JOIN videos v ON c.category_id = v.category_id
GROUP BY c.category_id, c.category_name
ORDER BY unique_video_count DESC;
```
```text
 category_id         category_name  unique_video_count
          24         Entertainment                3387
          10                 Music                1883
          25       News & Politics                1381
          22        People & Blogs                1331
          23                Comedy                1129
           1      Film & Animation                 829
          17                Sports                 797
          20                Gaming                 767
          26         Howto & Style                 743
          28  Science & Technology                 660
          27             Education                 654
           2      Autos & Vehicles                 415
          15        Pets & Animals                 395
          19       Travel & Events                 328
          29 Nonprofits & Activism                   0
          30                Movies                   0
          43                 Shows                   0
```

### Query 10 (`RIGHT JOIN`): Distinct videos per category
```sql
SELECT
    c.category_id,
    c.category_name,
    COUNT(DISTINCT v.video_id) AS distinct_videos
FROM videos v
RIGHT JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;
```
```text
 category_id         category_name  distinct_videos
           1      Film & Animation              829
           2      Autos & Vehicles              415
          10                 Music             1883
          15        Pets & Animals              395
          17                Sports              797
          19       Travel & Events              328
          20                Gaming              767
          22        People & Blogs             1331
          23                Comedy             1129
          24         Entertainment             3387
          25       News & Politics             1381
          26         Howto & Style              743
          27             Education              654
          28  Science & Technology              660
          29 Nonprofits & Activism                0
          30                Movies                0
          43                 Shows                0
```
