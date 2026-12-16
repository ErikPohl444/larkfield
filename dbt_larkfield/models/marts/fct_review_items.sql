select
    rank,
    category,
    severity,
    related_record_ids,
    summary,
    recommended_action,
    confidence
from {{ ref('int_policy_audit') }}
order by rank
