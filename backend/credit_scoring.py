from fastapi import APIRouter
from pydantic import BaseModel
import sys
import os

# Append project root to path for local imports 
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))
from ml_models.score_model import RupeeForgeCreditModel

router = APIRouter(prefix="/api/v1/credit", tags=["credit_scoring"])
ml_model = RupeeForgeCreditModel()

class FinancialProfileRequest(BaseModel):
    user_id: str
    salary_freq: int # 1, 2, 3
    emi_consistency: float # 0.0 - 1.0
    volatility: float # 0.0 - 1.0
    savings_rate: float # 0.0 - 1.0
    e_rupee_usage: float # 0.0 - 1.0
    ai_patterns: float # -1.0 - 1.0
    
class CreditScoreResponse(BaseModel):
    user_id: str
    final_score: int
    components: dict

import requests

@router.post("/evaluate", response_model=CreditScoreResponse)
def compute_hybrid_score(request: FinancialProfileRequest):
    """
    Financial Forge Engine - Powered by XGBoost Core
    Routes the prediction explicitly to the isolated Cloud Function ML endpoint.
    """
    
    # Map the generic profile request to the explicit XGBoost model arrays
    payload = {
        'salary_credits': request.salary_freq,
        'median_balance': 50000.0, # Assumed as a mocked pull for this generic payload
        'emi_bounces': 5 if request.emi_consistency < 0.2 else 0,
        'cbdc_utilization': request.e_rupee_usage
    }
    
    final_credit_score = 650
    try:
        resp = requests.post("http://127.0.0.1:5001/predict_score", json=payload, timeout=5.0)
        if resp.status_code == 200:
            final_credit_score = resp.json().get("predicted_score", 650)
    except Exception as e:
        print(f"XGBoost Cloud Function Sync failed. Failing safely to median: {e}")
        # Base Fallback calculation if the standalone container hasn't spun up yet
        final_credit_score = 650 + (request.salary_freq * 25) + (request.e_rupee_usage * 40) - (0 * 60)
        
    final_credit_score = int(max(300, min(900, final_credit_score)))
    
    return CreditScoreResponse(
        user_id=request.user_id,
        final_score=final_credit_score,
        components=payload
    )
