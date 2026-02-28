from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import Dict, Any, List
from sqlalchemy.orm import Session
from backend.database import get_db
from backend.models import Rule

router = APIRouter(prefix="/api/v1/rules", tags=["rules"])

class RuleEvaluationRequest(BaseModel):
    user_id: str
    amount: float
    category: str
    merchant_type: str

class RuleEvaluationResponse(BaseModel):
    allowed: bool
    reason: str
    triggered_actions: Dict[str, Any]

class RuleEngine:
    """Internal Executor & Validator class mapping JSON conditions to logical constraints."""
    
    @staticmethod
    def evaluate(eval_req: RuleEvaluationRequest, rules: List[Rule]) -> RuleEvaluationResponse:
        response = RuleEvaluationResponse(allowed=True, reason="All checks passed.", triggered_actions={})
        
        for rule in rules:
            condition = rule.json_condition
            rule_type = condition.get("type")
            
            # --- VALIDATORS --- 
            if rule_type == "block_category":
                blocked = [cat.upper() for cat in condition.get("blocked_categories", [])]
                if eval_req.category.upper() in blocked:
                    response.allowed = False
                    response.reason = f"Constraint Triggered: Category {eval_req.category} is blocked."
                    return response
                    
            elif rule_type == "purpose_lock":
                allowed = [cat.upper() for cat in condition.get("allowed_categories", [])]
                if eval_req.category.upper() not in allowed:
                    response.allowed = False
                    response.reason = f"Constraint Triggered: Funds are Purpose-Locked for {allowed}."
                    return response
            
            elif rule_type == "limit":
                max_amt = condition.get("max_amount", float('inf'))
                if eval_req.amount > max_amt:
                    response.allowed = False
                    response.reason = f"Constraint Triggered: Transaction exceeds strict limit of {max_amt}."
                    return response

            elif rule_type == "subsidy_expiry":
                # Simulated Expiry logic
                # Ideally compares timestamp of ledger against `expires_after_days`
                if eval_req.merchant_type.upper() == "EXPIRED_SUBSIDY_MOCK":
                    response.allowed = False
                    response.reason = "Constraint Triggered: These CBDC Subsidy funds have expired."
                    return response
            
            # --- EXECUTORS ---
            elif rule_type == "auto_save":
                trigger = condition.get("trigger", "SPEND")
                # Assuming all out-going transfers are SPEND in this context for now
                if trigger == "SPEND":
                    percentage = condition.get("percentage", 0)
                    auto_save_amt = eval_req.amount * (percentage / 100.0)
                    response.triggered_actions[f"auto_save_{rule.id}"] = round(auto_save_amt, 2)
                    response.reason += f" | Engine triggered {percentage}% Auto-Save."

        return response

@router.post("/evaluate", response_model=RuleEvaluationResponse)
def evaluate_transaction_route(request: RuleEvaluationRequest, db: Session = Depends(get_db)):
    """API endpoint called by the Wallet Interceptor to evaluate transaction rules locally."""
    rules = db.query(Rule).filter(Rule.user_id == request.user_id, Rule.is_active == True).all()
    return RuleEngine.evaluate(request, rules)

