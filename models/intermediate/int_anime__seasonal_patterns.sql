-- Intermediate: Seasonal release patterns and quality signals.
-- Answers: does release season correlate with rating or volume?

with titles as (
    select * from {{ ref('stg_anime__titles') }}
    where release_season is not null
      and release_year is not null
)

select
    release_season,
    release_year,
    count(*)                                        as titles_released,
    round(avg(rating), 2)                           as avg_rating,
    count(case when rating >= 4.0 then 1 end)       as premium_titles,
    count(case when format_type = 'TV' then 1 end)  as tv_count,
    count(case when format_type = 'Movie' then 1 end) as movie_count
from titles
group by release_season, release_year
