-- ============================================================================
-- TrendPulse: SQL Schema & Analytical Queries
-- Target dialect: SQLite 3.39+ (supports RIGHT JOIN and CHECK constraints)
-- MySQL equivalent setup notes:
--   CREATE DATABASE IF NOT EXISTS trendpulse_db;
--   USE trendpulse_db;
-- ============================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS trending_records;
DROP TABLE IF EXISTS videos;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE videos (
    video_id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    channel_title TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    publish_time TEXT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE trending_records (
    record_id INTEGER PRIMARY KEY,
    video_id TEXT NOT NULL,
    country TEXT NOT NULL CHECK (country IN ('US', 'GB', 'IN')),
    trending_date TEXT NOT NULL,
    views INTEGER NOT NULL CHECK (views >= 0),
    likes INTEGER NOT NULL CHECK (likes >= 0),
    dislikes INTEGER NOT NULL CHECK (dislikes >= 0),
    comment_count INTEGER NOT NULL CHECK (comment_count >= 0),
    UNIQUE (video_id, country, trending_date),
    FOREIGN KEY (video_id) REFERENCES videos(video_id)
);

-- ============================================================================
-- BASIC QUERIES (SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, Aliases)
-- ============================================================================

-- QUERY 1: Top 10 most-viewed trending records in the US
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

-- QUERY 2: Distinct countries present in trending_records
SELECT DISTINCT country AS country_code
FROM trending_records
ORDER BY country_code;

-- QUERY 3: Distinct category names in the categories lookup table
SELECT DISTINCT
    category_id,
    category_name AS category
FROM categories
ORDER BY category_id;

-- QUERY 4: High-engagement records in GB (1M+ views and 50k+ likes)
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

-- ============================================================================
-- GROUPING QUERIES (GROUP BY, Aggregates, HAVING)
-- ============================================================================

-- QUERY 5: Country-level record counts and view/like aggregates
SELECT
    country,
    COUNT(*) AS record_count,
    ROUND(AVG(views), 2) AS avg_views,
    MAX(views) AS max_views,
    SUM(likes) AS total_likes
FROM trending_records
GROUP BY country
ORDER BY record_count DESC;

-- QUERY 6: Categories with average views above 1,000,000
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

-- QUERY 7: Channels with at least 5 distinct trending videos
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

-- ============================================================================
-- JOIN QUERIES (INNER JOIN, LEFT JOIN, RIGHT JOIN)
-- ============================================================================

-- QUERY 8 (INNER JOIN): Category performance summary across all trending records.
-- Why INNER JOIN: Only categories that have matching videos and trending records
-- are needed to compute valid record counts and average view metrics.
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

-- QUERY 9 (LEFT JOIN): Check all lookup categories for video coverage.
-- Why LEFT JOIN: Preserves every row from the left table (categories) even if a
-- category has zero videos, allowing us to spot unused categories in the lookup.
SELECT
    c.category_id,
    c.category_name,
    COUNT(v.video_id) AS unique_video_count
FROM categories c
LEFT JOIN videos v ON c.category_id = v.category_id
GROUP BY c.category_id, c.category_name
ORDER BY unique_video_count DESC;

-- QUERY 10 (RIGHT JOIN): Count distinct videos per category starting from videos.
-- Why RIGHT JOIN: Preserves every category from the right-hand lookup table
-- (categories) regardless of whether any video in `videos` references it.
-- Note: Supported natively in SQLite 3.39.0+ (current runtime: 3.50.4). On older
-- SQLite versions, swap the table order and use LEFT JOIN as in Query 9.
SELECT
    c.category_id,
    c.category_name,
    COUNT(DISTINCT v.video_id) AS distinct_videos
FROM videos v
RIGHT JOIN categories c ON v.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;
