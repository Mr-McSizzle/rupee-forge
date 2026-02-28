from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel
from typing import List

router = APIRouter(prefix="/sandbox/fiu", tags=["sandbox-aa"])

class FIURequest(BaseModel):
    user_pan: str
    consent_handle: str

class BankStatementMock(BaseModel):
    bank_name: str
    account_type: str
    monthly_salary_credits: int
    bounced_emis_count: int
    average_balance_inr: float

@router.post("/fetch_data", response_model=List[BankStatementMock])
def mock_aa_data_fetch(request: FIURequest, x_rupeeforge_env: str = Header(None)):
    """
    Simulates the true FIU (Financial Information User) interface from the Sahamati standard.
    Returns mocked datasets (e.g. from HDFC or ICICI) formatted explicitly for our XGBoost engine
    to analyze EMI bounce rates and Average balances. 
    Requires strict Sandbox header validation.
    """
    if x_rupeeforge_env != "SANDBOX":
         raise HTTPException(status_code=403, detail="AA MOCK: Missing Regulatory Sandbox Header.")
         
    # Simulated mapping: A clean user
    if request.user_pan.startswith("A"): 
        return [
            BankStatementMock(
                bank_name="HDFC_MOCK", 
                account_type="SALARY",
                monthly_salary_credits=1,
                bounced_emis_count=0,
                average_balance_inr=85000.50
            )
        ]
        
    # Simulated mapping: A volatile user
    return [
         BankStatementMock(
             bank_name="ICICI_MOCK",
             account_type="SAVINGS",
             monthly_salary_credits=0,
             bounced_emis_count=2,
             average_balance_inr=1400.00
         )
    ]
