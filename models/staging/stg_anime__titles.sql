-- Staging: 1:1 with source. Clean, rename, cast. No joins, no logic.

with source as (
    select * from {{ ref('raw_anime') }}
),

cleaned as (
    select
        cast("Rank" as integer)                         as title_rank,
        "Name"                                          as title_name,
        "Japanese_name"                                 as title_name_jp,
        nullif(trim("Type"), '')                        as format_type,
        cast(nullif("Episodes", '') as integer)         as episode_count,
        nullif(trim("Studio"), '')                      as studio_name,
        nullif(trim("Release_season"), '')              as release_season,
        nullif(trim("Tags"), '')                        as tags_raw,
        cast(nullif("Rating", '') as decimal(3,1))      as rating,
        cast(nullif("Release_year", '') as integer)     as release_year,
        cast(nullif("End_year", '') as integer)         as end_year,
        nullif(trim("Description"), '')                 as description,
        nullif(trim("Content_Warning"), '')             as content_warning,
        nullif(trim("Related_Mange"), '')               as related_manga,
        nullif(trim("Related_anime"), '')               as related_anime_raw,
        nullif(trim("Voice_actors"), '')                as voice_actors_raw,
        nullif(trim("staff"), '')                       as staff_raw

    from source
    where "Name" is not null
)

select * from cleaned
