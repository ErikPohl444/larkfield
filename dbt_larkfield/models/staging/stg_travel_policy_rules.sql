select
    rule_id,
    rule_name,
    description,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number
from {{ source('larkfield_raw', 'raw_travel_policy_rules') }}
