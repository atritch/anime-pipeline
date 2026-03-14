-- Intermediate: Aggregate studio-level metrics.
-- Joins titles to compute per-studio performance indicators.

with titles as (
    select * from {{ ref('stg_anime__titles') }}
    where studio_name is not null
),

studio_stats as (
    select
        studio_name,
        count(*)                                            as total_titles,
        count(case when format_type = 'TV' then 1 end)     as tv_series_count,
        count(case when format_type = 'Movie' then 1 end)  as movie_count,
        round(avg(rating), 2)                               as avg_rating,
        max(rating)                                         as max_rating,
        min(release_year)                                   as first_release_year,
        max(release_year)                                   as latest_release_year,
        sum(coalesce(episode_count, 0))                     as total_episodes_produced
    from titles
    group by studio_name
)

select
    studio_name,
    total_titles,
    tv_series_count,
    movie_count,
    avg_rating,
    max_rating,
    first_release_year,
    latest_release_year,
    total_episodes_produced,
    latest_release_year - first_release_year                as years_active
from studio_stats
