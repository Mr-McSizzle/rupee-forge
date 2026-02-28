import pytest
from backend.rule_engine import RuleEngine, RuleEvaluationRequest
from backend.models import Rule
from fastapi.testclient import TestClient
from backend.main import app

client = TestClient(app)

MOCK_AUTO_SAVE_RULE = Rule(
  id="rule_1",
  user_id="mock_user",
  json_condition={"type": "auto_save", "percentage": 10.0, "dest": "vault"},
  is_active=True
)

MOCK_PURPOSE_LOCK = Rule(
  id="rule_2",
  user_id="mock_user",
  json_condition={"type": "purpose_lock", "allowed_categories": ["GROCERIES", "EDUCATION"]},
  is_active=True
)

# Mock login logic to get a token
def get_auth_token():
    res = client.post("/api/v1/auth/verify", json={"aadhaar_number": "888888888888", "otp": "123456"})
    return res.json().get("token", "")

class TestRulesAndLoans:

    def test_01_auto_save_executor(self):
        """Tests if the Rule Engine correctly parses dictionaries extracting exact 10% arrays."""
        req = RuleEvaluationRequest(user_id="mock_user", amount=500.0, category="ENTERTAINMENT", merchant_type="POS")
        result = RuleEngine.evaluate(req, [MOCK_AUTO_SAVE_RULE])
        
        assert result.allowed is True
        assert len(result.triggered_actions) > 0
        assert list(result.triggered_actions.values())[0] == 50.0  # 10% of 500

    def test_02_purpose_lock_validator(self):
        """Tests whether the Validator drops a 403 boolean on bad categories."""
        # Valid transaction
        req_valid = RuleEvaluationRequest(user_id="mock_user", amount=50.0, category="GROCERIES", merchant_type="POS")
        valid_res = RuleEngine.evaluate(req_valid, [MOCK_PURPOSE_LOCK])
        assert valid_res.allowed is True

        # Invalid transaction (blocked by JSON constraint)
        req_invalid = RuleEvaluationRequest(user_id="mock_user", amount=50.0, category="GAMBLING", merchant_type="POS")
        invalid_res = RuleEngine.evaluate(req_invalid, [MOCK_PURPOSE_LOCK])
        assert invalid_res.allowed is False

    def test_03_loan_orchestrator_rates(self):
        """Validates that a low Forge score receives a higher penalty APR % natively."""
        token = get_auth_token()
        headers = {"Authorization": f"Bearer {token}"}
        
        good_score = 850
        poor_score = 500

        res_good = client.post("/api/v1/loans/offers", json={"credit_score": good_score, "requested_amount": 100000}, headers=headers)
        res_poor = client.post("/api/v1/loans/offers", json={"credit_score": poor_score, "requested_amount": 100000}, headers=headers)

        assert res_good.status_code == 200
        assert res_poor.status_code == 200
        
        good_offers = res_good.json()
        poor_offers = res_poor.json()
        
        assert len(good_offers) > 0
        assert len(poor_offers) > 0
        
        rate_good = good_offers[0]["interest_rate"]
        rate_poor = poor_offers[0]["interest_rate"]
        
        assert rate_poor > rate_good
