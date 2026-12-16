select
    source,
    record_id,
    employee_id,
    trip_id,
    confidence,
    rationale
from "larkfield_dev"."main"."int_trip_grouping"
order by source, record_id