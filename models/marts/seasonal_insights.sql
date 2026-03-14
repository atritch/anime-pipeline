-- Mart: Seasonal release intelligence.
-- Answers: when is the best time to release, and how has that shifted?

with patterns as (
    select * from {{ ref('int_anime__seasonal_patterns') }}
),

season_totals as (
    select
        release_season,
        sum(titles_released)                    as total_titles,
        round(avg(avg_rating), 2)               as avg_rating,
        sum(premium_titles)                     as total_premium,
        sum(tv_count)                           as total_tv,
        sum(movie_count)                        as total_movies
    from patterns
    group by release_season
),

season_recent as (
    select
        release_season,
        sum(titles_released)                    as recent_titles,
        round(avg(avg_rating), 2)               as recent_avg_rating
    from patterns
    where release_year >= 2020
    group by release_season
)

select
    st.release_season,
    st.total_titles,
    st.avg_rating,
    st.total_premium,
    round(
        st.total_premium * 100.0 / nullif(st.total_titles, 0), 1
    )                                           as pct_premium,
    st.total_tv,
    st.total_movies,
    sr.recent_titles,
    sr.recent_avg_rating,
    case
        when sr.recent_avg_rating > st.avg_rating then 'heating up'
        when sr.recent_avg_rating < st.avg_rating then 'cooling down'
        else 'steady'
    end                                         as recent_trend
from season_totals st
left join season_recent sr on st.release_season = sr.release_season
order by st.total_titles desc
