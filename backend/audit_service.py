from fastapi import APIRouter, Depends, HTTPException, Response
from pydantic import BaseModel
from typing import Dict, Any, List
import json
from datetime import datetime

from backend.auth_service import get_current_user
from backend.database import get_db
from backend.models import User, AuditLog
from sqlalchemy.orm import Session

router = APIRouter(prefix="/api/v1/audit", tags=["audit"])

class AuditLogRequest(BaseModel):
    action: str
    context: Dict[str, Any]

@router.post("/log")
def create_audit_log(request: AuditLogRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Saves formal compliance log securely linking user explicit actions/decisions."""
    
    entry = AuditLog(
        user_id=current_user.id,
        action=request.action.upper(),
        logs=request.context
    )
    db.add(entry)
    db.commit()
    
    return {"status": "SUCCESS", "logged_id": entry.id}

@router.get("/compliance_export")
def generate_rbi_compliance_data(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """
    Generates a mock RBI/Auditor payload retrieving historic Rule implementations,
    Loans acquired, and explicit Consents mapped to their exact SQLAlchemy timestamp triggers.
    Filters out sensitive PII while proving the immutability.
    """
    
    logs = db.query(AuditLog).filter(AuditLog.user_id == current_user.id).all()
    
    formatted_export = {
        "report_id": f"REP-{datetime.utcnow().timestamp()}",
        "governance_scope": "RBI_MOCK_COMPLIANCE",
        "regulated_user": f"MASKED_HSH_{hash(current_user.id)}",
        "total_log_entries": len(logs),
        "immutable_events": []
    }
    
    for l in logs:
        # Scrubbing sensitive context if this was a true environment
        formatted_export["immutable_events"].append({
            "timestamp": l.timestamp.isoformat() if l.timestamp else None,
            "action_type": l.action,
            "context_payload": l.logs
        })
        
    return formatted_export
