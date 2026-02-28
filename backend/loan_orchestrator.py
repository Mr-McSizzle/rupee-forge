from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import List
from sqlalchemy.orm import Session
import uuid

from backend.auth_service import get_current_user
from backend.database import get_db
from backend.models import User, Wallet, AuditLog, Rule, Loan

router = APIRouter(prefix="/api/v1/loans", tags=["loans"])

class LoanOffer(BaseModel):
    offer_id: str
    nbfc_name: str
    amount: float
    interest_rate: float
    tenure_months: int

class LoanRequest(BaseModel):
    credit_score: int
    requested_amount: float

import requests

@router.post("/offers", response_model=List[LoanOffer])
def get_nbfc_offers(request: LoanRequest, current_user: User = Depends(get_current_user)):
    """Fetches dynamic loan parameters explicitly pulling from the NBFC Sandbox remote."""
    
    if request.credit_score < 500:
        return []
        
    try:
        # Route explicit outbound HTTP queries to the isolated Sandbox
        resp = requests.post(
            "http://127.0.0.1:8000/sandbox/nbfc/query_offers",
            json={
                "fsp_id": "RF_APP_01",
                "user_forge_score": request.credit_score,
                "requested_amount": request.requested_amount
            },
            headers={"X-RupeeForge-Env": "SANDBOX"},
            timeout=5.0
        )
        
        if resp.status_code == 200:
            remote_offers = resp.json()
            validated_offers = []
            for remote in remote_offers:
                 validated_offers.append(LoanOffer(
                     offer_id=str(uuid.uuid4()),
                     nbfc_name=remote["provider"],
                     amount=request.requested_amount,
                     interest_rate=remote["interest_rate_pct"],
                     tenure_months=remote["max_tenure_months"]
                 ))
            return validated_offers
        else:
            raise HTTPException(status_code=502, detail="NBFC Gateway Rejected the payload bounds.")
            
    except requests.exceptions.RequestException:
        # Graceful fallback if the uvicorn sandbox hasn't booted properly yet
        base_rate = 10.5
        penalty_multiplier = max(0, (850 - request.credit_score) / 100.0)
        dynamic_rate = round(base_rate + (penalty_multiplier * 1.5), 2)
        
        return [LoanOffer(
            offer_id=str(uuid.uuid4()),
            nbfc_name="Fallback Local Mock",
            amount=request.requested_amount,
            interest_rate=dynamic_rate,
            tenure_months=36
        )]
    
@router.post("/accept/{offer_id}")
def accept_loan_offer(offer_id: str, amount: float, purpose: str, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Accepts a loan, logs commissions, and crucially disburses programmable e-Rupee."""
    
    # 1. Provide CBDC E-Rupee Disbursal 
    wallet = db.query(Wallet).filter(Wallet.user_id == current_user.id, Wallet.type == "e-Rupee").first()
    if not wallet:
        raise HTTPException(status_code=404, detail="e-Rupee CBDC wallet missing.")
        
    wallet.balance += amount
    
    # 2. Programmable Rule Injection: Purpose Lock
    # Binds the disbursed funds strictly to the purpose indicated by the NBFC
    rule = Rule(
        id=f"rule_{uuid.uuid4().hex[:8]}",
        user_id=current_user.id,
        json_condition={"type": "purpose_lock", "allowed_categories": [purpose.upper()]},
        is_active=True
    )
    db.add(rule)
    
    # 3. Log Commission structure for generic platform usage
    commission = amount * 0.015 # Platform charges 1.5% fee to NBFC
    audit_entry = AuditLog(
        user_id=current_user.id,
        action="LOAN_DISBURSED",
        logs={"offer_id": offer_id, "amount": amount, "platform_commission": commission, "purpose_lock": purpose.upper()}
    )
    db.add(audit_entry)
    
    db.commit()
    
    return {"status": "SUCCESS", "message": f"Loan Disbursal of {amount} routed to e-Rupee via Purpose-Lock ({purpose.upper()})."}

