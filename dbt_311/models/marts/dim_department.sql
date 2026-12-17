select
    s.department                as department_code,
    n.department_name
from (select distinct department from {{ ref('stg_requests') }}) s
left join {{ ref('department_names') }} n
    on s.department = n.department_code
where s.department is not null