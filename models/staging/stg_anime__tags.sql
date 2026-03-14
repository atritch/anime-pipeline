-- Staging: Explode comma-separated tags into one row per title-tag pair.
-- This normalization makes downstream filtering and aggregation clean.

with titles as (
    select
        title_rank,
        title_name,
        tags_raw
    from {{ ref('stg_anime__titles') }}
    where tags_raw is not null
),

split_tags as (
    select
        title_rank,
        title_name,
        trim(unnest(string_to_array(tags_raw, ','))) as tag
    from titles
)

select
    title_rank,
    title_name,
    lower(tag) as tag
from split_tags
where tag != ''
