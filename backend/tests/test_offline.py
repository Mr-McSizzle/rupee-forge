import pytest
import time
from backend.offline_crypto import offline_crypto

class TestOfflineCryptographicBoundaries:
    def test_crypto_engine_double_spend_prevention(self):
        """Ensure Offline CBDC models throw when identical signature nonces are consumed twice."""
        nonce = "mock_nonce_123"
        
        # 1st Sync (Should Pass)
        assert offline_crypto.is_double_spend(nonce) == False
        # Register the nonce
        offline_crypto.register_nonce(nonce)
        
        # 2nd Sync Identical Nonce (Should Throw Double-Spend failure)
        assert offline_crypto.is_double_spend(nonce) == True
        
    def test_crypto_engine_time_expiration(self):
        """Ensure Offline CBDC models enforce the strict 24hr offline RBI limit cap constraints."""
        # Current time
        valid_time = time.time() - 3600 # 1 hour ago
        assert offline_crypto.is_expired(valid_time) == False
        
        # Expired time (48 hours ago)
        expired_time = time.time() - (48 * 3600)
        assert offline_crypto.is_expired(expired_time) == True
