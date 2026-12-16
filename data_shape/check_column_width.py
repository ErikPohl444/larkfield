import glob
import csv
import os

data_dir = "/Users/erikpohl/repos/larkfield/source_material/Data"
output_csv = "/Users/erikpohl/repos/larkfield/results/nonconforming_columnwidth.csv"

nonconforming_rows = []

for fpath in sorted(glob.glob(os.path.join(data_dir, "*.csv"))):
    fname = os.path.basename(fpath)
    with open(fpath, "r", encoding="utf-8", errors="replace") as f:
        reader = csv.reader(f)
        header = next(reader, None)
        if not header:
            continue
        expected_cols = len(header)
        
        row_num = 1 # Header is row 1
        for row in reader:
            row_num += 1
            actual_cols = len(row)
            if actual_cols != expected_cols:
                nonconforming_rows.append({
                    "filename": fname,
                    "row number": row_num,
                    "expected rows": expected_cols,
                    "actual rows": actual_cols
                })

os.makedirs(os.path.dirname(output_csv), exist_ok=True)
with open(output_csv, "w", encoding="utf-8", newline="") as out:
    writer = csv.DictWriter(out, fieldnames=["filename", "row number", "expected rows", "actual rows"])
    writer.writeheader()
    for r in nonconforming_rows:
        writer.writerow(r)

print(f"Found {len(nonconforming_rows)} non-conforming column width rows. Written to {output_csv}")
