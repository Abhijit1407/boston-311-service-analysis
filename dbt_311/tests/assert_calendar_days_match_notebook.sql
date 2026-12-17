select s.case_id
from {{ ref('stg_requests') }} s
join boston311.raw.requests_311 r
  on s.case_id = r.case_enquiry_id::varchar
where try_to_double(r.resolution_days) is not null
  and s.resolution_calendar_days_utc != try_to_double(r.resolution_days)