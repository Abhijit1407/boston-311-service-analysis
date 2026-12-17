select
    case_id,
    opened_at,
    sla_target_at,
    closed_at,
    on_time,
    case_status,
    department,
    neighborhood,
    request_type,
    reason,
    channel,
    resolution_days,
    open_year,
    open_month_name,
    open_day_of_week
from {{ ref('stg_requests') }}