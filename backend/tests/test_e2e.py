import pytest
from fastapi.testclient import TestClient
import json
import os

from backend.main import app
from backend.database import get_db, Base, engine

client = TestClient(app)

@pytest.fixture(scope="module", autouse=True)
def setup_database():
    """Builds a temporary SQLite mocking schema for safe CI testing."""
    os.environ["USE_SQLITE_MOCK"] = "1"
    Base.metadata.create_all(bind=engine)
    yield
    pass

class TestRupeeForgeE2E:
    user_token = None
    user_id = None
    wallet_id_cbdc = None
    wallet_id_upi = None

    def test_01_onboarding_and_encryption(self):
        res = client.post("/api/v1/auth/verify", json={
            "aadhaar_number": "123456789012",
            "otp": "123456"
        })
        assert res.status_code == 200
        data = res.json()
        assert "token" in data
        assert data["kyc_status"] == "VERIFIED_AES"
        TestRupeeForgeE2E.user_token = data["token"]
        TestRupeeForgeE2E.user_id = data["user_id"]
        
    def test_02_wallet_generation(self):
        headers = {"Authorization": f"Bearer {TestRupeeForgeE2E.user_token}"}
        res = client.get("/api/v1/wallet/balances", headers=headers)
        assert res.status_code == 200
        wallets = res.json()
        assert isinstance(wallets, list)
        assert len(wallets) >= 2 

        for w in wallets:
            if w.get("type") == "e-Rupee":
                TestRupeeForgeE2E.wallet_id_cbdc = w.get("wallet_id")
                
    def test_03_transaction_with_nlp_categorization(self):
        headers = {"Authorization": f"Bearer {TestRupeeForgeE2E.user_token}"}
        payload = {
            "from_wallet": TestRupeeForgeE2E.wallet_id_cbdc,
            "to_address": "mock_receiver_123", 
            "amount": 500,
            "category": "FOOD" # In real life, NLP categorizes this before hitting transfer
        }
        res = client.post("/api/v1/wallet/transfer", headers=headers, json=payload)
        
        assert res.status_code == 200
        assert res.json().get("status") == "SUCCESS"
             
    def test_04_rule_engine_purpose_lock_block(self):
        headers = {"Authorization": f"Bearer {TestRupeeForgeE2E.user_token}"}
        payload = {
            "from_wallet": TestRupeeForgeE2E.wallet_id_cbdc,
            "to_address": "mock_casino_999",
            "amount": 1000,
            "category": "GAMBLING"
        }
        res = client.post("/api/v1/wallet/transfer", headers=headers, json=payload)
        assert res.status_code == 403
        assert "Transaction blocked by Rule Engine" in res.json().get("detail", "")
        
    def test_05_hybrid_score_generation(self):
        headers = {"Authorization": f"Bearer {TestRupeeForgeE2E.user_token}"}
        payload = {
            "user_id": TestRupeeForgeE2E.user_id,
            "salary_freq": 1,
            "emi_consistency": 0.9,
            "volatility": 0.1,
            "savings_rate": 0.3,
            "e_rupee_usage": 0.6,
            "ai_patterns": 0.5
        }
        res = client.post("/api/v1/credit/evaluate", headers=headers, json=payload)
        assert res.status_code == 200
        assert 300 <= res.json()["final_score"] <= 900
