-- Mart: Genre health report for analyst consumption.
-- Answers: which genres are growing, shrinking, or peaking in quality?

with trends as (
    select * from {{ ref('int_anime__genre_trends') }}
),

genre_summary as (
    select
        genre,
        sum(title_count)                                as all_time_titles,
        round(avg(avg_rating), 2)                       as all_time_avg_rating,
        max(release_year)                               as most_recent_year,
        min(release_year)                               as earliest_year
    from trends
    group by genre
),

recent_window as (
    select
        genre,
        sum(title_count)                                as recent_titles,
        round(avg(avg_rating), 2)                       as recent_avg_rating
    from trends
    where release_year >= 2018
    group by genre
),

report as (
    select
        gs.genre,
        gs.all_time_titles,
        gs.all_time_avg_rating,
        gs.earliest_year,
        gs.most_recent_year,
        rw.recent_titles,
        rw.recent_avg_rating,

        -- trend signal: is recent quality above or below lifetime average?
        case
            when rw.recent_avg_rating > gs.all_time_avg_rating then 'improving'
            when rw.recent_avg_rating < gs.all_time_avg_rating then 'declining'
            else 'stable'
        end                                             as quality_trend,

        -- share of recent output
        round(
            rw.recent_titles * 100.0 / nullif(gs.all_time_titles, 0), 1
        )                                               as pct_titles_since_2018

    from genre_summary gs
    left join recent_window rw on gs.genre = rw.genre
    where gs.all_time_titles >= 10  -- filter rare tags
)

select * from report
order by all_time_titles desc
