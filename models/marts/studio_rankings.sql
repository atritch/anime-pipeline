-- Mart: Studio leaderboard for downstream dashboards.
-- Answers: which studios produce the highest quality and volume?

with studios as (
    select * from {{ ref('int_anime__studio_performance') }}
    where total_titles >= 5  -- filter noise from one-off studios
),

ranked as (
    select
        studio_name,
        total_titles,
        tv_series_count,
        movie_count,
        total_episodes_produced,
        avg_rating,
        max_rating,
        first_release_year,
        latest_release_year,
        years_active,

        -- composite quality-volume score
        round(
            (avg_rating * 0.6) + (ln(total_titles + 1) * 0.4), 2
        )                                               as quality_volume_score,

        rank() over (order by avg_rating desc)          as rank_by_rating,
        rank() over (order by total_titles desc)        as rank_by_volume
    from studios
)

select * from ranked
order by quality_volume_score desc
