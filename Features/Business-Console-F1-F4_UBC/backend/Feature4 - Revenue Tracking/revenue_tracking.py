"""Feature 4: revenue records, invoices, CSV imports, and dashboard analytics."""
import csv
import io
import os
from datetime import date, timedelta
from uuid import uuid4

from fastapi import APIRouter, Depends, File, HTTPException, UploadFile
from pydantic import BaseModel, Field
from sqlalchemy import func
from sqlalchemy.orm import Session
from groq import Groq

import models
from database import get_db

router = APIRouter(prefix="/revenue", tags=["Revenue Tracking"])
DEMO_USER = "demo-user"


class RevenueInput(BaseModel):
    client: str = Field("Direct customer", min_length=1, max_length=160)
    service: str = Field("General", min_length=1, max_length=160)
    source: str = Field("Manual", min_length=1, max_length=80)
    description: str = ""
    amount: float = Field(..., gt=0)
    status: str = "collected"
    occurred_on: str = Field(default_factory=lambda: date.today().isoformat())
    due_on: str | None = None
    recurring: bool = False


class RevenueQuestion(BaseModel):
    question: str = Field(..., min_length=1, max_length=2000)


def _record(row):
    return {key: getattr(row, key) for key in (
        "id", "client", "service", "source", "description", "amount",
        "status", "occurred_on", "due_on", "recurring")}


def _all(db):
    rows = db.query(models.RevenueEntry).filter_by(user_id=DEMO_USER).all()
    today = date.today().isoformat()
    for row in rows:
        if row.status == "pending" and row.due_on and row.due_on < today:
            row.status = "overdue"
    if rows:
        db.commit()
    return rows


@router.get("/entries")
def list_entries(db: Session = Depends(get_db)):
    return [_record(x) for x in sorted(_all(db), key=lambda x: x.occurred_on, reverse=True)]


@router.post("/entries", status_code=201)
def create_entry(req: RevenueInput, db: Session = Depends(get_db)):
    if req.status not in {"collected", "pending", "overdue"}:
        raise HTTPException(400, "Status must be collected, pending, or overdue")
    row = models.RevenueEntry(id=str(uuid4()), user_id=DEMO_USER, **req.model_dump())
    db.add(row)
    db.commit()
    db.refresh(row)
    return _record(row)


@router.delete("/entries/{entry_id}")
def delete_entry(entry_id: str, db: Session = Depends(get_db)):
    row = db.query(models.RevenueEntry).filter_by(id=entry_id, user_id=DEMO_USER).first()
    if not row:
        raise HTTPException(404, "Revenue entry not found")
    db.delete(row)
    db.commit()
    return {"status": "ok"}


@router.post("/import")
async def import_csv(file: UploadFile = File(...), db: Session = Depends(get_db)):
    if not file.filename or not file.filename.lower().endswith(".csv"):
        raise HTTPException(400, "Upload a CSV file")
    raw = await file.read()
    try:
        reader = csv.DictReader(io.StringIO(raw.decode("utf-8-sig")))
        if not reader.fieldnames:
            raise ValueError("CSV must contain a header row")
        headers = {h.strip().lower().replace(" ", "_"): h for h in reader.fieldnames if h}
        def value(row, *keys, default=""):
            for key in keys:
                if key in headers and row.get(headers[key]) not in (None, ""):
                    return row[headers[key]].strip()
            return default
        imported = []
        for n, item in enumerate(reader, 2):
            try:
                amount = float(value(item, "amount", "revenue", "total" ).replace(",", "").replace("$", ""))
                if amount <= 0:
                    continue
                status = value(item, "status", default="collected").lower()
                if status in {"paid", "complete", "completed"}: status = "collected"
                if status not in {"collected", "pending", "overdue"}: status = "collected"
                row = models.RevenueEntry(
                    id=str(uuid4()), user_id=DEMO_USER,
                    client=value(item, "client", "customer", "customer_name", default="Direct customer"),
                    service=value(item, "service", "product", default="General"),
                    source=value(item, "source", "payment_method", default="CSV import"),
                    description=value(item, "description", "invoice", "invoice_number", default="Imported revenue"),
                    amount=amount, status=status,
                    occurred_on=value(item, "date", "occurred_on", "invoice_date", default=date.today().isoformat()),
                    due_on=value(item, "due_date", "due_on") or None,
                    recurring=value(item, "recurring", default="false").lower() in {"true", "yes", "1"},
                )
                db.add(row); imported.append(row)
            except (ValueError, AttributeError) as exc:
                raise ValueError(f"Invalid amount or row at CSV line {n}") from exc
        db.commit()
        return {"imported": len(imported)}
    except (UnicodeDecodeError, csv.Error, ValueError) as exc:
        db.rollback()
        raise HTTPException(400, str(exc)) from exc


@router.get("/dashboard")
def dashboard(db: Session = Depends(get_db)):
    rows = _all(db)
    today = date.today()
    month_prefix = today.strftime("%Y-%m")
    collected = [r for r in rows if r.status == "collected"]
    month_collected = [r for r in collected if r.occurred_on.startswith(month_prefix)]
    gross = sum(r.amount for r in rows)
    collected_total = sum(r.amount for r in collected)
    outstanding = sum(r.amount for r in rows if r.status in {"pending", "overdue"})
    mrr = sum(r.amount for r in collected if r.recurring)
    source_map, client_map, service_map, months = {}, {}, {}, {}
    for r in rows:
        source_map[r.source] = source_map.get(r.source, 0) + r.amount
        client_map[r.client] = client_map.get(r.client, 0) + r.amount
        service_map[r.service] = service_map.get(r.service, 0) + r.amount
        month = r.occurred_on[:7]
        if len(month) == 7:
            months[month] = months.get(month, 0) + (r.amount if r.status == "collected" else 0)
    prev_prefix = (today.replace(day=1) - timedelta(days=1)).strftime("%Y-%m")
    prior = sum(r.amount for r in collected if r.occurred_on.startswith(prev_prefix))
    current = sum(r.amount for r in month_collected)
    growth = ((current-prior)/prior*100) if prior else (100.0 if current else 0.0)
    avg_invoice = sum(r.amount for r in rows)/len(rows) if rows else 0
    insights = []
    if outstanding:
        insights.append(f"${outstanding:,.0f} is awaiting collection. Follow up on pending and overdue invoices.")
    if mrr:
        insights.append(f"Recurring revenue contributes ${mrr:,.0f} per month; monitor renewals to protect this baseline.")
    if growth < 0:
        insights.append("Collected revenue is below last month. Review client renewals and pipeline activity.")
    elif current and growth > 0:
        insights.append(f"Collected revenue is up {growth:.1f}% against last month.")
    if not insights:
        insights.append("Add revenue entries or import a CSV to start seeing tailored revenue insights.")
    return {
        "gross_revenue": gross, "net_revenue": collected_total, "collected_revenue": collected_total,
        "outstanding_revenue": outstanding, "revenue_growth_pct": growth,
        "average_invoice_value": avg_invoice, "mrr": mrr, "month_revenue": current,
        "month_label": today.strftime("%B %Y"),
        "timeline": [{"month": k, "revenue": months[k]} for k in sorted(months)[-12:]],
        "sources": [{"name": k, "amount": v} for k, v in sorted(source_map.items(), key=lambda x:-x[1])],
        "clients": [{"name": k, "amount": v} for k, v in sorted(client_map.items(), key=lambda x:-x[1])[:6]],
        "services": [{"name": k, "amount": v} for k, v in sorted(service_map.items(), key=lambda x:-x[1])[:6]],
        "recent": [_record(r) for r in sorted(rows, key=lambda x:x.occurred_on, reverse=True)[:8]],
        "insights": insights,
    }


@router.post("/ask")
def ask_elly(req: RevenueQuestion, db: Session = Depends(get_db)):
    """Answer a question using the user's revenue dashboard as context."""
    summary = dashboard(db)
    api_key = os.getenv("GROQ_API_KEY")
    if not api_key:
        raise HTTPException(503, "Ask Elly requires GROQ_API_KEY in the backend environment.")
    context = {
        "gross_revenue": summary["gross_revenue"],
        "net_revenue": summary["net_revenue"],
        "collected_revenue": summary["collected_revenue"],
        "outstanding_revenue": summary["outstanding_revenue"],
        "revenue_growth_pct": summary["revenue_growth_pct"],
        "average_invoice_value": summary["average_invoice_value"],
        "monthly_recurring_revenue": summary["mrr"],
        "timeline": summary["timeline"],
        "top_clients": summary["clients"],
        "revenue_sources": summary["sources"],
        "current_insights": summary["insights"],
    }
    try:
        completion = Groq(api_key=api_key).chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[
                {"role": "system", "content": (
                    "You are Elly, a concise revenue tracking assistant. Answer using the supplied "
                    "dashboard data, distinguish collected from outstanding revenue, and do not "
                    "invent figures. If the data cannot answer something, say so. Give practical "
                    "next steps when useful. Format currency as USD."
                )},
                {"role": "user", "content": f"Revenue dashboard data: {context}\n\nQuestion: {req.question}"},
            ],
            temperature=0.35,
            max_tokens=700,
        )
        answer = completion.choices[0].message.content or "I couldn't prepare an answer. Please try again."
        return {"answer": answer}
    except Exception as exc:
        raise HTTPException(502, f"Ask Elly could not complete the request: {exc}") from exc
