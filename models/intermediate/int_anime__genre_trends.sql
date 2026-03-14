-- Intermediate: Genre popularity and quality trends over time.
-- Joins tags back to titles to compute per-genre, per-year metrics.

with titles as (
    select * from {{ ref('stg_anime__titles') }}
    where release_year is not null
),

tags as (
    select * from {{ ref('stg_anime__tags') }}
),

genre_year as (
    select
        t.tag                                   as genre,
        titles.release_year,
        count(*)                                as title_count,
        round(avg(titles.rating), 2)            as avg_rating,
        count(case
            when titles.rating >= 4.0 then 1
        end)                                    as highly_rated_count
    from tags t
    inner join titles
        on t.title_rank = titles.title_rank
    group by t.tag, titles.release_year
)

select
    genre,
    release_year,
    title_count,
    avg_rating,
    highly_rated_count,
    round(
        highly_rated_count * 100.0 / nullif(title_count, 0), 1
    )                                           as pct_highly_rated,
    sum(title_count) over (
        partition by genre
        order by release_year
    )                                           as cumulative_titles
from genre_year
