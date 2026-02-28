from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded

from backend.auth_service import router as auth_router
from backend.wallet_service import router as wallet_router
from backend.rule_engine import router as rule_router
from backend.credit_scoring import router as credit_router
from backend.loan_orchestrator import router as loan_router
from backend.cashback_engine import router as cashback_router
from backend.insights_engine import router as insights_router
from backend.audit_service import router as audit_router
from backend.database import Base, engine

# External Sandbox Mocks
from backend.external.rbi_api import router as ext_rbi_router
from backend.external.gst_api import router as ext_gst_router
from backend.external.nbfc_api import router as ext_nbfc_router
from backend.external.aa_api import router as ext_aa_router

# Initialize the SQLAlchemy Database Schema creation
Base.metadata.create_all(bind=engine)

# Configure DDoS Rate Limiting
limiter = Limiter(key_func=get_remote_address)

app = FastAPI(title="RupeeForge API Gateway", version="1.1.0", description="Python Microservices Backend for RupeeForge")

# Bind Rate Limit Handlers
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:8081", "http://localhost:8080", "http://127.0.0.1:8081", "http://127.0.0.1:8080", "http://10.0.2.2:8080"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
# Wire all microservice route handlers
app.include_router(auth_router)
app.include_router(wallet_router)
app.include_router(rule_router)
app.include_router(credit_router)
app.include_router(loan_router)
app.include_router(cashback_router)
app.include_router(insights_router)
app.include_router(audit_router)

# External Sandbox integrations
app.include_router(ext_rbi_router)
app.include_router(ext_gst_router)
app.include_router(ext_nbfc_router)
app.include_router(ext_aa_router)

@app.get("/")
def read_root():
    return {"message": "Welcome to RupeeForge API Gateway. Check /docs for full API definitions."}
