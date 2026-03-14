-- Custom test: catch data quality issues where release_year is in the future.

select
    title_rank,
    title_name,
    release_year
from {{ ref('stg_anime__titles') }}
where release_year > extract(year from current_date) + 1
