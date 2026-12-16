select
    customer_id,
    customer_name,
    home_currency,
    default_policy_set,
    status,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from {{ source('larkfield_raw', 'raw_customers') }}
