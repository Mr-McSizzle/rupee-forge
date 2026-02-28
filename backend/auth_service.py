import jwt
import datetime
from fastapi import APIRouter, HTTPException, Depends
from fastapi.security import OAuth2PasswordBearer
from pydantic import BaseModel
from sqlalchemy.orm import Session
import os

from backend.database import get_db
from backend.security.encryption import aes_crypto
from backend.database import get_db
from backend.models import User

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])
SECRET_KEY = os.getenv("JWT_SECRET", "super_secret_jwt_key")
ALGORITHM = "HS256"

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/api/v1/auth/verify")

class AuthRequest(BaseModel):
    aadhaar_number: str
    otp: str

class AuthResponse(BaseModel):
    token: str
    user_id: str
    kyc_status: str
    is_new_user: bool

@router.post("/verify", response_model=AuthResponse)
def verify_otp(request: AuthRequest, db: Session = Depends(get_db)):
    """Mocks Aadhaar OTP verification to issue a JWT token & sync DB."""
    if len(request.aadhaar_number) != 12 or len(request.otp) != 6:
        raise HTTPException(status_code=400, detail="Invalid format. Requires 12-digit Aadhaar and 6-digit OTP.")
    
    # Secure ID Generation: Do not store raw numeric hashes, encrypt the PII seed.
    encrypted_aadhaar = aes_crypto.encrypt_data(request.aadhaar_number)
    user_id = f"usr_sec_{request.aadhaar_number[-4:]}"
    kyc_status = "VERIFIED_AES"
    
    # Sync with Database
    db_user = db.query(User).filter(User.id == user_id).first()
    is_new = False
    
    if not db_user:
        is_new = True
        db_user = User(id=user_id, kyc_status=kyc_status, score=650)
        db.add(db_user)
        db.commit()
        db.refresh(db_user)

        
        import uuid
        from backend.models import Rule
        # Seed user with default Mock JSON Rules
        # 1. Purpose Lock against Gambling
        rule1 = Rule(
            id=f"rule_{uuid.uuid4().hex[:8]}",
            user_id=user_id,
            json_condition={"type": "block_category", "blocked_categories": ["GAMBLING"]},
            is_active=True
        )
        # 2. 10% Auto-save on all SPEND logic
        rule2 = Rule(
            id=f"rule_{uuid.uuid4().hex[:8]}",
            user_id=user_id,
            json_condition={"type": "auto_save", "percentage": 10, "trigger": "SPEND"},
            is_active=True
        )
        # 3. Purpose-Lock enforcing 'EDUCATION' only (Default Inactive so we don't block all normal tests)
        rule3 = Rule(
            id=f"rule_{uuid.uuid4().hex[:8]}",
            user_id=user_id,
            json_condition={"type": "purpose_lock", "allowed_categories": ["EDUCATION", "BOOKS"]},
            is_active=False
        )
        
        db.add_all([rule1, rule2, rule3])
        db.commit()
    
    payload = {
        "sub": db_user.id,
        "kyc": db_user.kyc_status,
        "exp": datetime.datetime.utcnow() + datetime.timedelta(hours=24)
    }
    
    token = jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)
    
    return AuthResponse(token=token, user_id=db_user.id, kyc_status=db_user.kyc_status, is_new_user=is_new)

def get_current_user(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)):
    """Dependency to retrieve the current DB User from a JWT Token"""
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id = payload.get("sub")
        if user_id is None:
            raise HTTPException(status_code=401, detail="Invalid auth credentials")
    except jwt.PyJWTError:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
        
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
        
    return user
