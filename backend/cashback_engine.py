from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session
from datetime import datetime, timedelta
import uuid

from backend.auth_service import get_current_user
from backend.database import get_db
from backend.models import User, Wallet, AuditLog

router = APIRouter(prefix="/api/v1/cashback", tags=["cashback"])

class CashbackRequest(BaseModel):
    transaction_amount: float
    merchant_category: str
    wallet_type: str # 'UPI' or 'e-Rupee'
    
class CashbackResponse(BaseModel):
    cashback_amount: float
    message: str
    sponsor: str

class ROICheckResponse(BaseModel):
    campaign_id: str
    total_distributed: float
    conversion_rate: float
    expired_clawbacks: float

# Internal Mock Campaigns DB
ACTIVE_CAMPAIGNS = {
    "promos": [
        {"id": "camp_zomato_01", "sponsor": "Zomato", "category": "FOOD", "match_rate": 0.05, "expires_in_days": 1},
        {"id": "camp_gov_subsidy", "sponsor": "Govt_India", "category": "ESSENTIALS", "match_rate": 0.01, "expires_in_days": 30}
    ]
}

@router.post("/calculate", response_model=CashbackResponse)
def calculate_cashback(request: CashbackRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Calculates cashback dynamically to incentive e-Rupee adoption, funded by simulated Sponsors."""
    amount = 0.0
    message = "No cashback"
    sponsor = "RupeeForge"
    
    # 1. Base Layer Platform Rewards
    if request.wallet_type.lower() == "e-rupee":
        # 1.5% cashback on CBDC vs 0.5% on standard UPI
        amount = request.transaction_amount * 0.015
        message = "1.5% e-Rupee special cashback applied!"
    elif request.wallet_type.lower() == "upi":
        amount = request.transaction_amount * 0.005
        message = "0.5% standard cashback applied."
        
    # 2. Sponsor Campaign Overlays
    for camp in ACTIVE_CAMPAIGNS["promos"]:
        if request.merchant_category.upper() == camp["category"]:
            sponsor_bonus = request.transaction_amount * camp["match_rate"]
            amount += sponsor_bonus
            message += f" Plus {camp['match_rate']*100}% sponsored by {camp['sponsor']}."
            sponsor = camp['sponsor']
            break
            
    # 3. Dispense to CBDC Wallet
    if amount > 0:
         wallet = db.query(Wallet).filter(Wallet.user_id == current_user.id, Wallet.type == "e-Rupee").first()
         if wallet:
             wallet.balance += round(amount, 2)
             db.commit()
             
    return CashbackResponse(cashback_amount=round(amount, 2), message=message.strip(), sponsor=sponsor)

@router.get("/sponsor/{campaign_id}/roi", response_model=ROICheckResponse)
def check_campaign_roi(campaign_id: str, db: Session = Depends(get_db)):
    """Provides Sponsor endpoints to verify conversion efficiency of issued rewards."""
    # Mocking ROI aggregation logic:
    # In reality, this queries Transaction logs looking for specific `rules_applied` keys matching the campaign_id
    
    return ROICheckResponse(
        campaign_id=campaign_id,
        total_distributed=14500.50, # INR value given as tokens
        conversion_rate=0.88,       # 88% of tokens were eventually spent
        expired_clawbacks=1750.00   # INR logically expired and reclaimed
    )
