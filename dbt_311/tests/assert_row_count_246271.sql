select 1
from (select count(*) as n from {{ ref('stg_requests') }})
where n != 246271