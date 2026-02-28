from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List
from sqlalchemy.orm import Session
from .tls_mock import make_secure_request_mock
from backend.auth_service import get_current_user
from backend.models import User, Wallet, Transaction
from backend.database import get_db

router = APIRouter(prefix="/api/v1/wallet", tags=["wallet"])

class WalletBalanceResponse(BaseModel):
    wallet_id: str
    type: str
    balance: float

class TransactionRequest(BaseModel):
    from_wallet: str
    to_address: str
    amount: float
    category: str
    
class TransactionResponse(BaseModel):
    transaction_id: str
    status: str
    rules_triggered: List[str]

@router.get("/balances", response_model=List[WalletBalanceResponse])
def get_balances(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Aggregates UPI and e-Rupee wallets for the authenticated user."""
    user_id = current_user.id
    
    # Query Database for existing wallets
    wallets = db.query(Wallet).filter(Wallet.user_id == user_id).all()
    
    # Auto-Provisioning for Mock Environments
    if not wallets:
        upi_wallet = Wallet(id=f"upi_{user_id}", user_id=user_id, type="UPI", balance=15000.50, encrypted_auth="aes_mock")
        cbdc_wallet = Wallet(id=f"cbdc_{user_id}", user_id=user_id, type="e-Rupee", balance=2500.00, encrypted_auth="aes_mock")
        db.add_all([upi_wallet, cbdc_wallet])
        db.commit()
        
        wallets = [upi_wallet, cbdc_wallet]
        
    responses = []
    for w in wallets:
        responses.append(WalletBalanceResponse(wallet_id=w.id, type=w.type, balance=w.balance))
        
    return responses

import uuid
from datetime import datetime
from backend.rule_engine import RuleEngine, RuleEvaluationRequest
from backend.models import Rule

@router.post("/transfer", response_model=TransactionResponse)
def transfer_funds(request: TransactionRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Initiates a token transfer, intercepted by Rule Engine for constraints."""
    if request.amount <= 0:
        raise HTTPException(status_code=400, detail="Invalid amount")
        
    wallet = db.query(Wallet).filter(Wallet.id == request.from_wallet, Wallet.user_id == current_user.id).first()
    if not wallet:
        raise HTTPException(status_code=404, detail="Wallet not found or not owned by user.")
        
    if wallet.balance < request.amount:
        raise HTTPException(status_code=400, detail="Insufficient funds")

    # 1. Evaluate Rule Constraints (Interceptor)
    eval_req = RuleEvaluationRequest(user_id=current_user.id, amount=request.amount, category=request.category, merchant_type="STANDARD")
    active_rules = db.query(Rule).filter(Rule.user_id == current_user.id, Rule.is_active == True).all()
    
    rule_res = RuleEngine.evaluate(eval_req, active_rules)
    
    if not rule_res.allowed:
        raise HTTPException(status_code=403, detail=f"Transaction blocked by Rule Engine: {rule_res.reason}")

    # 2. Execute Transfer Ledger Mutations
    wallet.balance -= request.amount
    tx_id = f"tx_{uuid.uuid4().hex[:8]}"
    
    new_tx = Transaction(
        id=tx_id,
        wallet_id=wallet.id,
        amount=-request.amount,
        type="DEBIT",
        category=request.category,
        rules_applied=rule_res.triggered_actions,  # E.g., Auto-Save payloads
    )
    
    db.add(new_tx)
    db.commit()
    
    return TransactionResponse(
        transaction_id=tx_id,
        status="SUCCESS",
        rules_triggered=list(rule_res.triggered_actions.keys())
    )

class OfflineTransaction(BaseModel):
    from_wallet: str
    amount: float
    category: str
    nonce: str
    timestamp: float
    signature: str

class OfflineSyncRequest(BaseModel):
    transactions: List[OfflineTransaction]

from backend.offline_crypto import offline_crypto

@router.post("/sync_offline")
def sync_offline_ledger(request: OfflineSyncRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Merges batched local NFC transactions back into the master ledger once online, preventing double-spends."""
    
    synced_count = 0
    failed_count = 0
    errors = []
    
    for tx in request.transactions:
         # 1. Validation: Timestamps
         if offline_crypto.is_expired(tx.timestamp):
             failed_count += 1
             errors.append(f"Nonce {tx.nonce} rejected: Offline token expired (>24hrs).")
             continue
             
         # 2. Validation: Double Spends
         if offline_crypto.is_double_spend(tx.nonce):
             failed_count += 1
             errors.append(f"Nonce {tx.nonce} rejected: Double-spend detected.")
             continue
             
         # 3. Validation: Cryptographic Signature
         payload_mock = {"amount": tx.amount, "nonce": tx.nonce}
         if not offline_crypto.verify_offline_signature(tx.signature, payload_mock):
             failed_count += 1
             errors.append(f"Nonce {tx.nonce} rejected: Invalid ECDSA local signature.")
             continue
         
         # 4. Process Ledger
         wallet = db.query(Wallet).filter(Wallet.id == tx.from_wallet, Wallet.user_id == current_user.id, Wallet.type == "e-Rupee").first()
         if wallet and wallet.balance >= tx.amount:
             wallet.balance -= tx.amount
             new_db_tx = Transaction(
                id=f"tx_off_{uuid.uuid4().hex[:8]}",
                wallet_id=wallet.id,
                amount=-tx.amount,
                type="DEBIT",
                category=tx.category,
                rules_applied={"offline_sync_nonce": tx.nonce}
             )
             db.add(new_db_tx)
             
             # Register Nonce to mock blockchain tracking
             offline_crypto.register_nonce(tx.nonce)
             
             synced_count += 1
         else:
             failed_count += 1
             errors.append(f"Nonce {tx.nonce} failed: Exceeds true online balance.")
             
    db.commit()
    return {
        "status": "COMPLETED" if failed_count == 0 else "PARTIAL_SUCCESS",
        "synced": synced_count,
        "failed": failed_count,
        "errors": errors
    }
