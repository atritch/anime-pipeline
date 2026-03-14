-- Custom test: ensure no ratings fall outside the expected 0-5 scale.

select
    title_rank,
    title_name,
    rating
from {{ ref('stg_anime__titles') }}
where rating is not null
  and (rating < 0 or rating > 5)
