# Finance Note: Travel Spend and Emissions Audit (March–June 2025)

**To:** Omar Saleh, Controller  
**From:** Forward Deployed Engineer  
**Date:** March 2025  
**Subject:** Trusted View of Travel Spend, Emissions, and Policy Exceptions for March–June 2025 (Larkfield)  

---

## Executive Summary

As Larkfield Bio prepares for go-live following our agreement with Clarasight, establishing trusted financial and environmental baselines is paramount. We have successfully ingested, cleansed, and reconciled extracts from all six operational systems (TMC bookings, online booking tool searches, corporate card feeds, expense reports, HR roster, and flight/hotel feeds) into a unified pipeline.

For the audit period (March through June 2025), Larkfield incurred **$56,026.00** in travel spend across **16** business trips, generating **21,979.11 kg CO2e** in total carbon emissions (Flights: 19,733.91 kg, Hotels: 2,245.20 kg, Rail: 0.00 kg).

---

## Key Findings & Recommendations

### 1. Spend and Emissions Reconciliation
- **Spend:** Reconciled across TMC official bookings, corporate card charges, and expense reimbursements using a strict financial source-of-truth hierarchy to eliminate double-counting of package bookings.
- **Emissions:** Computed using great-circle Haversine distances on airport coordinates multiplied by emission factors by cabin and distance tier, plus hotel room nights and rail factors.

### 2. Ranked Policy Exceptions & Action Items for Finance

- **[High] Rank 1 (Hotel Rate Cap):** Hotel Cosmopolitan Las Vegas in Las Vegas charged nightly rate $489.00 exceeding city cap $275.00
  *Recommended Action:* Finance should review rate cap exception and require pre-approval.

- **[High] Rank 2 (Hotel Rate Cap):** Hotel London Bridge Hotel in London charged nightly rate $355.00 exceeding city cap $350.00
  *Recommended Action:* Finance should review rate cap exception and require pre-approval.

- **[High] Rank 3 (Eligibility & Status):** Traveler Katherine Doyle traveled during inactive status (employment end date: 2025-04-01).
  *Recommended Action:* HR and Security should review post-termination travel authorization.

- **[Medium] Rank 4 (Expense Compliance):** Expense entry X3043 (Software, $89.00) lacks a Trip Reference code.
  *Recommended Action:* Require employee to attach trip reference code on expense submission.

- **[Medium] Rank 5 (Expense Compliance):** Expense entry X3039 (Rail, $175.00) lacks a Trip Reference code.
  *Recommended Action:* Require employee to attach trip reference code on expense submission.



---
*Prepared as part of the Clarasight Forward Deployed Engineering Implementation.*
