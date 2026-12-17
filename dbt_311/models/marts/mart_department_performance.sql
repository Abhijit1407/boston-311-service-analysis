select
    d.department_code,
    d.department_name,
    count(*)                                                      as requests,
    round(avg(f.resolution_days), 1)                              as avg_days_to_close,
    round(100 * count_if(f.on_time = 'ONTIME') / count(*), 1)     as pct_on_time
from {{ ref('fct_requests') }} f
join {{ ref('dim_department') }} d
    on f.department = d.department_code
group by 1, 2