import glob
import csv
import re
import json
import os

data_dir = "/Users/erikpohl/repos/larkfield/source_material/Data"
csv_files = sorted(glob.glob(os.path.join(data_dir, "*.csv")))

email_regex = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
date_regex = re.compile(r"^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}:\d{2})?")
id_regex = re.compile(r"^[A-Za-z0-9_\-\.]+$")

def get_weight(col_name, table_name):
    col_lower = col_name.lower()
    # 3.0x weight for primary keys, foreign/join keys, entity/trip matching fields (IDs, emails, names, locators/references, dates)
    key_terms = [
        "id", "email", "name", "locator", "reference", "code", "date", "time", 
        "check_in", "check_out", "transaction_date", "post_date", "search_timestamp",
        "employee", "traveler", "requester"
    ]
    if any(k in col_lower for k in ["id", "email", "locator", "reference", "booking_reference", "record_locator"]):
        return 3.0
    if any(k in col_lower for k in ["date", "time", "name", "code", "airport", "city", "country"]):
        return 3.0
        
    # 1.5x weight for operational/numeric/status/code fields
    op_terms = [
        "amount", "usd", "rate", "fees", "status", "action", "cabin", "carrier", 
        "flight", "nights", "currency", "purpose", "channel", "category", "lat", "lon",
        "latitude", "longitude", "lowest", "selected", "result_count", "approval"
    ]
    if any(o in col_lower for o in op_terms):
        return 1.5
        
    # 1.0x weight for free-text/descriptive fields (hotel_name, merchant_name, title, department, etc.)
    return 1.0

def evaluate_conformance(col_name, val):
    if val is None or str(val).strip() == "" or str(val).strip().lower() in ["nan", "null", "none"]:
        return False, "null"
        
    val_str = str(val).strip()
    col_lower = col_name.lower()
    
    # Email check
    if "email" in col_lower:
        if email_regex.match(val_str):
            return True, "valid_email"
        else:
            return False, "invalid_email"
            
    # Date check
    if any(d in col_lower for d in ["date", "time", "check_in", "check_out", "timestamp"]):
        if date_regex.match(val_str):
            return True, "valid_date"
        else:
            return False, "invalid_date"
            
    # Numeric check
    if any(n in col_lower for n in ["amount", "usd", "rate", "fees", "lat", "lon", "latitude", "longitude", "count", "nights", "last4"]):
        try:
            float(val_str)
            return True, "valid_numeric"
        except ValueError:
            return False, "invalid_numeric"
            
    # General ID / Code / Status check
    if id_regex.match(val_str):
        return True, "valid_format"
        
    return True, "valid_general"

results = {}

for fpath in csv_files:
    fname = os.path.basename(fpath)
    with open(fpath, "r", encoding="utf-8", errors="replace") as f:
        reader = csv.DictReader(f)
        fieldnames = reader.fieldnames or []
        rows = list(reader)
        
    total_rows = len(rows)
    col_stats = {}
    
    table_weighted_sum = 0.0
    table_weight_total = 0.0
    table_unweighted_nonconform_sum = 0.0
    
    for col in fieldnames:
        null_count = 0
        conforming_count = 0
        distinct_vals = set()
        
        for row in rows:
            val = row.get(col)
            distinct_vals.add(val)
            is_null, reason = evaluate_conformance(col, val)
            if reason == "null":
                null_count += 1
            elif is_null:
                conforming_count += 1
                
        # Non-conforming includes nulls + invalid format values
        non_conforming_count = total_rows - conforming_count if total_rows > 0 else 0
        not_conform_pct = (non_conforming_count / total_rows * 100.0) if total_rows > 0 else 0.0
        
        weight = get_weight(col, fname)
        
        table_weighted_sum += (not_conform_pct / 100.0) * weight
        table_weight_total += weight
        table_unweighted_nonconform_sum += (not_conform_pct / 100.0)
        
        col_stats[col] = {
            "total_rows": total_rows,
            "null_count": null_count,
            "distinct_count": len(distinct_vals),
            "conforming_count": conforming_count,
            "non_conforming_count": non_conforming_count,
            "not_conform_pct": round(not_conform_pct, 2),
            "weight": weight,
            "sample_values": list(sorted(list(distinct_vals)))[:5]
        }
        
    table_weighted_nonconform_pct = (table_weighted_sum / table_weight_total * 100.0) if table_weight_total > 0 else 0.0
    table_unweighted_nonconform_pct = (table_unweighted_nonconform_sum / len(fieldnames) * 100.0) if len(fieldnames) > 0 else 0.0
    
    results[fname] = {
        "row_count": total_rows,
        "column_count": len(fieldnames),
        "weighted_nonconform_pct": round(table_weighted_nonconform_pct, 2),
        "unweighted_nonconform_pct": round(table_unweighted_nonconform_pct, 2),
        "columns": col_stats
    }

print(json.dumps(results, indent=2))
