from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel
import uuid
import time
import hashlib

router = APIRouter(prefix="/sandbox/rbi", tags=["sandbox-rbi"])

class TokenRequest(BaseModel):
    fiu_id: str
    amount: float
    purpose_code: str

class TokenResponse(BaseModel):
    batch_id: str
    tokens_issued: int
    total_value: float
    cryptographic_proof: str
    expiry_timestamp: float

@router.post("/issue_cbdc", response_model=TokenResponse)
def mock_rbi_issue_tokens(request: TokenRequest, x_rupeeforge_env: str = Header(None)):
    """
    Simulates the RBI's programmatic CBDC issuance endpoint.
    Strictly accepts requests tagged with the Sandbox compliance header.
    """
    
    if x_rupeeforge_env != "SANDBOX":
        raise HTTPException(status_code=403, detail="RBI MOCK: Missing Regulatory Sandbox Header.")
        
    if request.amount <= 0:
        raise HTTPException(status_code=400, detail="RBI MOCK: Invalid token issuance amount.")

    batch = f"rbi_b_{uuid.uuid4().hex[:8]}"
    proof = hashlib.sha256(f"{batch}{request.amount}{request.purpose_code}".encode()).hexdigest()
    
    return TokenResponse(
        batch_id=batch,
        tokens_issued=int(request.amount), # 1 e-Rupee = 1 Token
        total_value=request.amount,
        cryptographic_proof=proof,
        # Tokens map to a strict 1-year RBI lifecycle
        expiry_timestamp=time.time() + (86400 * 365) 
    )
