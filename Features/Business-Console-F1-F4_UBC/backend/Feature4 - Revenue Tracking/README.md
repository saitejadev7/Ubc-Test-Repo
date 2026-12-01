# Feature 4 - Revenue Tracking

Feature 4 is implemented by the root-level `backend/revenue_tracking.py` router,
the React page at `frontend/src/Feature4 - Revenue Tracking/pages/RevenueTrackingPage.tsx`,
and the Flutter page at `flutter_frontend/lib/f4/revenue_tracking_page.dart`.
The router is included by `backend/main.py`; revenue entries are persisted in
the shared SQLAlchemy database as `revenue_entries`.

## API

- `GET /revenue/dashboard` - KPI totals, monthly timeline, source/client/service
  summaries, recent entries, and rule-based recommendations.
- `GET /revenue/entries` - list invoice and payment records.
- `POST /revenue/entries` - add a manual record. Status is `collected`,
  `pending`, or `overdue`.
- `DELETE /revenue/entries/{id}` - remove a record.
- `POST /revenue/import` - import a CSV file.

CSV accepts an amount column named `amount`, `revenue`, or `total`. Optional
columns include `client`/`customer`, `service`/`product`, `source` or
`payment_method`, `description` or `invoice_number`, `status`, `date`,
`due_date`, and `recurring`.

The dashboard currently supports manual entry and CSV import. Live payment,
banking, and CRM synchronization needs provider credentials and webhook
configuration; none are configured in this project.
