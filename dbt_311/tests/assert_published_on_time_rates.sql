select *
from {{ ref('mart_department_performance') }}
where (department_code = 'PWDx' and pct_on_time != 88.1)
   or (department_code = 'BTDT' and pct_on_time != 32.7)