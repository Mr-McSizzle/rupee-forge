from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import List, Dict, Any
import numpy as np

from backend.auth_service import get_current_user
from backend.models import User, Transaction
from backend.database import get_db
from sqlalchemy.orm import Session
from ml_models.ai_categorizer import categorizer_instance

router = APIRouter(prefix="/api/v1/insights", tags=["insights"])

# --- Models ---
class ChatRequest(BaseModel):
    prompt: str
    
class ChatResponse(BaseModel):
    reply: str
    tokens_used: int

class CategorizationRequest(BaseModel):
    description: str

class AnomalyReport(BaseModel):
    user_id: str
    flagged_transactions: List[str]
    forecasted_savings: float
    risk_modifier: float

# --- AI Endpoints ---

@router.post("/categorize")
def categorize_transaction(request: CategorizationRequest):
    """Uses Scikit-Learn pipeline to auto-categorize raw merchant text."""
    category = categorizer_instance.categorize(request.description)
    return {"description": request.description, "category": category}

from ml_models.fraud_model import fraud_detector
from backend.models import Wallet

@router.get("/anomalies")
def detect_anomalies(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Mocks LSTM pattern detection logic to find deviating spends & triggers Fraud locks on Structuring."""
    
    # Fetch user transactions
    txs = db.query(Transaction).join(Wallet).filter(Wallet.user_id == current_user.id, Transaction.amount < 0).all()
    
    if not txs:
        return {"user_id": current_user.id, "flagged_transactions": [], "fraud_flags": [], "risk_modifier": 0.5, "wallet_frozen": False}
        
    amounts = [abs(t.amount) for t in txs]
    mean_spend = float(np.mean(amounts))
    std_dev = float(np.std(amounts))
    
    flagged = []
    # Identify transactions 2 standard deviations above normative spend
    for t in txs:
        if abs(t.amount) > (mean_spend + (2 * std_dev)):
            flagged.append(t.id)
            
    # Process extreme Fraud Classification
    # We pass the last 15 DB transactions to the Fraud Model to scan for CBDC Micro-Structuring
    recent_dicts = [{"amount": abs(t.amount)} for t in reversed(txs[-15:])]
    fraud_report = fraud_detector.evaluate_wallet_risk(recent_dicts, mean_spend)
    
    wallet_frozen = False
    if fraud_report["is_fraudulent"]:
         cbdc_wallet = db.query(Wallet).filter(Wallet.user_id == current_user.id, Wallet.type == "e-Rupee").first()
         if cbdc_wallet:
              # Explicitly Freeze the Wallets in the DB
              cbdc_wallet.encrypted_auth = "FROZEN_FRAUD_DETECTED"
              db.commit()
              wallet_frozen = True
    
    # AI Risk Modifier: Penalizes if too many anomalies exist, boosts if extremely stable
    volatility_ratio = len(flagged) / len(txs)
    risk_modifier = 0.5 - (volatility_ratio) # +0.5 to -0.5
    
    return {
        "user_id": current_user.id,
        "flagged_transactions": flagged,
        "fraud_flags": fraud_report["flags"],
        "risk_modifier": round(risk_modifier, 2),
        "wallet_frozen": wallet_frozen
    }

@router.post("/cfo-chat", response_model=ChatResponse)
def cfo_chatbot(request: ChatRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Mocks Gemini API integration with dynamic context-injection mapping NLP Categories."""
    
    # 1. Fetch live metrics
    score = current_user.score
    
    # 2. Extract top spending NLP Categories from the user's ledger
    txs = db.query(Transaction).join(Wallet).filter(Wallet.user_id == current_user.id, Transaction.amount < 0).all()
    top_category = "GENERAL"
    
    if txs:
        cat_totals = {}
        for t in txs:
            cat_totals[t.category] = cat_totals.get(t.category, 0) + abs(t.amount)
        if cat_totals:
            top_category = max(cat_totals, key=cat_totals.get)
            
    # 3. Construct System Prompt template
    context = f"SYSTEM: You are a strict CA/CFO. The user has a Forge Score of {score} and spends most on {top_category}."
    
    # 4. Simulated Gemini processing 
    prompt_lower = request.prompt.lower()
    
    reply = ""
    if "forecast" in prompt_lower or "pattern" in prompt_lower:
        reply = f"Based on your recent API metrics and SCORE of {score}, cutting non-essential {top_category} costs next week can boost your EMI probability by 12%."
    elif "score" in prompt_lower:
        reply = f"Your score is strictly tied to your CBDC volume. You are at {score}/900. To optimize, switch 30% of your {top_category} overhead to programmable e-Rupee."
    else:
        reply = "I require focused queries regarding tax optimization, cash-flow forecasting, or Forge Score acceleration."

    return ChatResponse(reply=f"[Gemini NLP Context] {reply}", tokens_used=184)

@router.get("/audit_export")
def generate_tax_audit_payload(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Aggregates ML Categories into a standardized JSON payload designed to pipe to a PDF Generator."""
    txs = db.query(Transaction).join(Wallet).filter(Wallet.user_id == current_user.id).all()
    
    totals_by_category = {}
    total_spend = 0
    for t in txs:
        if t.amount < 0:
            cat = t.category
            amt = abs(t.amount)
            totals_by_category[cat] = totals_by_category.get(cat, 0) + float(amt)
            total_spend += float(amt)
            
    # Mocking explicit GST / Section 80C compliance buckets
    tax_export = {
        "user_id": current_user.id,
        "fiscal_year": "2025-2026",
        "total_expenditure_inr": total_spend,
        "projected_gst_deductions_18_pct": totals_by_category.get("B2B_SERVICES", 0) * 0.18,
        "projected_80c_health_deductions": totals_by_category.get("HEALTH", 0),
        "raw_category_metrics": totals_by_category,
        "compliance_status": "VERIFIED_AUDIT"
    }
    
    return {"pdf_ready_payload": tax_export}
