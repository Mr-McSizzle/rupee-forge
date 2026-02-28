import hashlib
import time

class OfflineCryptoEngine:
    """
    Simulates ECDSA device-side token signing and backend double-spend verification.
    """
    def __init__(self):
        # In-memory mock for processed nonces (double-spend registry)
        # In production this would be backed by Redis or an SQL Table.
        self.processed_nonces = set()
        
    def verify_offline_signature(self, signature: str, payload_data: dict) -> bool:
        """
        Mocks ECDSA verification. 
        In strict CBDC reality, this decrypts the device-bound public key and asserts the payload.
        """
        if not signature:
            return False
            
        # We simulate a valid signature check. A valid signature in this mock 
        # is just the word 'valid_ecdsa_' prepended to the hashed tx amount via Mobile.
        expected_mock = f"valid_ecdsa_{payload_data.get('amount', 0)}"
        
        return expected_mock in signature

    def is_double_spend(self, nonce: str) -> bool:
        """Checks if the unique transaction hash has already been synced."""
        if nonce in self.processed_nonces:
            return True
        return False
        
    def register_nonce(self, nonce: str):
        """Records the token hash to prevent future processing."""
        self.processed_nonces.add(nonce)

    def is_expired(self, tx_timestamp: float) -> bool:
        """Validates that the offline token isn't older than the RBI 24hr limit."""
        current_time = time.time()
        # 24 hours in seconds = 86400
        if current_time - tx_timestamp > 86400:
            return True
        return False

# Singleton
offline_crypto = OfflineCryptoEngine()
