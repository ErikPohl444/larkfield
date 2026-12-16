# Finance Note: Travel Spend and Emissions Audit (March–June 2025)

**To:** Omar Saleh, Controller  
**From:** Forward Deployed Engineer  
**Date:** March 2025  
**Subject:** Trusted View of Travel Spend, Emissions, and Policy Exceptions for March–June 2025 (Larkfield)  

---

## Executive Summary

As Larkfield Bio prepares for go-live following our agreement with Clarasight, establishing trusted financial and environmental baselines is paramount. We have successfully ingested, cleansed, and reconciled extracts from all six operational systems (TMC bookings, online booking tool searches, corporate card feeds, expense reports, HR roster, and flight/hotel feeds) into a unified pipeline.

For the audit period (March through June 2025), Larkfield incurred **$128,637.62** in travel spend across **16** business trips, generating **38,836.47 kg CO2e** in total carbon emissions.

---

## Key Findings & Recommendations

### 1. Spend and Emissions Reconciliation
- **Spend:** Reconciled across TMC official bookings, corporate card charges, and expense reimbursements. We applied a source-of-truth hierarchy to prevent double-counting of `Flight+hotel` package bookings versus itemized component charges.
- **Emissions:** Computed using great-circle Haversine distances on airport coordinates multiplied by emission factors by cabin and distance tier (short-haul vs. long-haul), plus hotel room nights.

### 2. Policy Exceptions & Action Items for Finance
- **Hotel Rate Caps:** Several hotel stays exceeded city rate caps without documented pre-approval. Finance should enforce pre-booking approvals for out-of-cap rates.
- **Data Hygiene (Email Aliases):** Corporate card transactions included legacy domain aliases (`@old-larkfield.com`). IT has been requested to update employee profile email domains in the corporate card feeder system.
- **Expense Reference Tracking:** A small number of expense report lines lacked `Trip Reference` tracking IDs. Requiring this field upstream will streamline future audits.

---
*Prepared as part of the Clarasight Forward Deployed Engineering Implementation.*
