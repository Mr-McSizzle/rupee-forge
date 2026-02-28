from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel
from typing import List

router = APIRouter(prefix="/sandbox/nbfc", tags=["sandbox-nbfc"])

class NBFCQuery(BaseModel):
    fsp_id: str
    user_forge_score: int
    requested_amount: float

class LoanOffer(BaseModel):
    provider: str
    interest_rate_pct: float
    max_tenure_months: int
    approval_chance: str

@router.post("/query_offers", response_model=List[LoanOffer])
def mock_nbfc_offers(request: NBFCQuery, x_rupeeforge_env: str = Header(None)):
    """
    Simulates external NBFC platforms (e.g. Bajaj Finserv, Muthoot) returning dynamic 
    loan parameters matching the parsed Forge Score.
    """
    if x_rupeeforge_env != "SANDBOX":
         raise HTTPException(status_code=403, detail="NBFC MOCK: Missing Regulatory Sandbox Header.")
         
    offers = []
    
    # Provider 1: Standard Bank Mock
    if request.user_forge_score > 750:
         offers.append(LoanOffer(provider="HDFC_MOCK", interest_rate_pct=10.2, max_tenure_months=60, approval_chance="PRE_APPROVED"))
    elif request.user_forge_score > 600:
         offers.append(LoanOffer(provider="HDFC_MOCK", interest_rate_pct=13.5, max_tenure_months=36, approval_chance="PENDING_REVIEW"))
         
    # Provider 2: Aggressive NBFC Mock
    offers.append(LoanOffer(
        provider="FINSERV_MOCK", 
        interest_rate_pct= 18.0 - (request.user_forge_score / 200), # Mathematical slide
        max_tenure_months=24, 
        approval_chance="INSTANT_DISBURSAL" if request.user_forge_score > 550 else "REJECTED"
    ))
    
    return offers
