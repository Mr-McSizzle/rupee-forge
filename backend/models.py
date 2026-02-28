from sqlalchemy import Column, Integer, String, Float, ForeignKey, DateTime, JSON, Boolean
from sqlalchemy.orm import relationship
from datetime import datetime
from .database import Base

class User(Base):
    __tablename__ = "users"
    id = Column(String, primary_key=True, index=True) # UUID or Aadhaar hash
    kyc_status = Column(String, default="PENDING")
    score = Column(Integer, default=650)
    consents = Column(JSON, default=dict) # e.g., {"data_sharing": True}
    
    wallets = relationship("Wallet", back_populates="user")
    rules = relationship("Rule", back_populates="user")
    scores = relationship("ScoreHistory", back_populates="user")
    loans = relationship("Loan", back_populates="user")
    audits = relationship("AuditLog", back_populates="user")

class Wallet(Base):
    __tablename__ = "wallets"
    id = Column(String, primary_key=True, index=True)
    user_id = Column(String, ForeignKey("users.id"))
    type = Column(String) # 'UPI' or 'e-Rupee'
    balance = Column(Float, default=0.0)
    encrypted_auth = Column(String) # AES-256 encrypted mock API tokens
    
    user = relationship("User", back_populates="wallets")
    transactions = relationship("Transaction", back_populates="wallet")

class Transaction(Base):
    __tablename__ = "transactions"
    id = Column(String, primary_key=True, index=True)
    wallet_id = Column(String, ForeignKey("wallets.id"))
    amount = Column(Float)
    type = Column(String) # 'CREDIT' or 'DEBIT'
    category = Column(String) # e.g., 'FOOD', 'EMI'
    rules_applied = Column(JSON, default=list) # List of rule IDs applied
    timestamp = Column(DateTime, default=datetime.utcnow)
    
    wallet = relationship("Wallet", back_populates="transactions")

class Rule(Base):
    __tablename__ = "rules"
    id = Column(String, primary_key=True, index=True)
    user_id = Column(String, ForeignKey("users.id"))
    json_condition = Column(JSON) # e.g. {"type": "auto-save", "percentage": 10}
    is_active = Column(Boolean, default=True)
    
    user = relationship("User", back_populates="rules")

class ScoreHistory(Base):
    __tablename__ = "scores"
    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.id"))
    computed_score = Column(Integer)
    history_log = Column(JSON) # Factors affecting the score
    timestamp = Column(DateTime, default=datetime.utcnow)
    
    user = relationship("User", back_populates="scores")

class Loan(Base):
    __tablename__ = "loans"
    id = Column(String, primary_key=True, index=True)
    user_id = Column(String, ForeignKey("users.id"))
    nbfc_mock_id = Column(String)
    offer_details = Column(JSON) # e.g. {"amount": 50000, "interest": 12.5}
    status = Column(String, default="OFFERED") # 'OFFERED', 'ACCEPTED', 'REJECTED'
    
    user = relationship("User", back_populates="loans")

class AuditLog(Base):
    __tablename__ = "audits"
    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.id"))
    action = Column(String) # e.g., 'CONSENT_GRANTED', 'LOAN_APPROVED'
    logs = Column(JSON) # Detailed context
    timestamp = Column(DateTime, default=datetime.utcnow)
    
    user = relationship("User", back_populates="audits")
