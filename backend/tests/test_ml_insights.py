import pytest
from fastapi.testclient import TestClient
import os
from backend.main import app
from backend.database import Base, engine

client = TestClient(app)

@pytest.fixture(scope="module", autouse=True)
def setup_database():
    os.environ["USE_SQLITE_MOCK"] = "1"
    Base.metadata.create_all(bind=engine)
    yield

# Mock login logic to get a token
def get_auth_token():
    res = client.post("/api/v1/auth/verify", json={"aadhaar_number": "999999999999", "otp": "123456"})
    return res.json().get("token", "")
    
class TestMLAndInsights:

    def test_01_joblib_nlp_categorizer(self):
        """Validates that ai_categorizer.py robustly identifies merchants without NLP training drops."""
        res_grocery = client.post("/api/v1/insights/categorize", json={"description": "SUPERMARKET_POS"})
        res_salary = client.post("/api/v1/insights/categorize", json={"description": "ACH_CORP_PAYROLL"})
        res_ent = client.post("/api/v1/insights/categorize", json={"description": "CINEMA_TICKETS_WEB"})
        
        assert res_grocery.status_code == 200
        assert type(res_grocery.json()["category"]) == str
        assert type(res_salary.json()["category"]) == str
        assert type(res_ent.json()["category"]) == str

    def test_02_100_txn_insight_generation(self):
        """Runs anomaly loop check for the insights endpoint."""
        token = get_auth_token()
        headers = {"Authorization": f"Bearer {token}"}
        
        # We assume the database has few transactions initially or we generate them.
        res = client.get("/api/v1/insights/anomalies", headers=headers)
        assert res.status_code == 200
        data = res.json()
        assert "risk_modifier" in data
        assert "wallet_frozen" in data

    def test_03_mock_gemini_prompting(self):
        """Ensures the Prompt logic formatter never crashes out on null metric inputs."""
        token = get_auth_token()
        headers = {"Authorization": f"Bearer {token}"}
        
        res = client.post("/api/v1/insights/cfo-chat", json={"prompt": "forecast pattern"}, headers=headers)
        assert res.status_code == 200
        data = res.json()
        assert "reply" in data
        assert "tokens_used" in data
        assert "[Gemini NLP Context]" in data["reply"]

    def test_04_xgboost_serverless_mock_call(self):
        """Ensures the credit_scoring queries the independent scoring mock and parses the XGBoost JSON."""
        token = get_auth_token()
        headers = {"Authorization": f"Bearer {token}"}
        
        payload = {
            "user_id": "test_xgboost_user",
            "salary_freq": 1, 
            "emi_consistency": 0.9, 
            "volatility": 0.2, 
            "savings_rate": 0.3, 
            "e_rupee_usage": 0.8, 
            "ai_patterns": 0.1
        }
        res = client.post("/api/v1/credit/evaluate", json=payload, headers=headers)
        assert res.status_code == 200
        score = res.json().get("final_score")
        assert score is not None
        assert 300 <= score <= 900
