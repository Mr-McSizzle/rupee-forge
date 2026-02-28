from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel
from typing import List

router = APIRouter(prefix="/sandbox/gstn", tags=["sandbox-gstn"])

class GSTRequest(BaseModel):
    gstin: str
    b2b_invoices: List[dict]

class RebateResponse(BaseModel):
    gstin: str
    eligible_rebate_inr: float
    verification_status: str

@router.post("/calculate_rebate", response_model=RebateResponse)
def mock_gst_rebate(request: GSTRequest, x_rupeeforge_env: str = Header(None)):
    """
    Simulates the GSTN corporate rebate querying system.
    Parses submitted mock CBDC invoices to calculate eligible GST offsets.
    """
    if x_rupeeforge_env != "SANDBOX":
        raise HTTPException(status_code=403, detail="GSTN MOCK: Missing Regulatory Sandbox Header.")
        
    total_eligible = 0.0
    for inv in request.b2b_invoices:
        # Assuming an 18% GST rebate on verifiable B2B transactions
        if inv.get('category') == "B2B_SERVICES" and inv.get('amount', 0) > 0:
            total_eligible += (inv['amount'] * 0.18)
            
    return RebateResponse(
        gstin=request.gstin,
        eligible_rebate_inr=round(total_eligible, 2),
        verification_status="PROVISIONAL_SANDBOX_SUCCESS"
    )
