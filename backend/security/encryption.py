import os
from cryptography.fernet import Fernet

class CryptoEngine:
    """
    AES-256 Symmetric Encryption Wrapper.
    Uses the `cryptography.fernet` module to safely encrypt PII (e.g., PAN, Aadhaar)
    before it hits standard SQLite/PostgreSQL storage.
    """
    def __init__(self):
        # In a real deployed environment, this key would be managed 
        # via AWS KMS, GCP Secret Manager, or strict ENV vars.
        # For this mock sandbox, we check an ENV or generate a transient one.
        key = os.environ.get("RUPEE_AES_KEY")
        if not key:
            self._key = Fernet.generate_key()
        else:
            self._key = key.encode()
            
        self.cipher = Fernet(self._key)

    def encrypt_data(self, plaintext: str) -> str:
        """Encrypts UTF-8 string data."""
        if not plaintext:
            return ""
        encrypted = self.cipher.encrypt(plaintext.encode('utf-8'))
        return encrypted.decode('utf-8')

    def decrypt_data(self, ciphertext: str) -> str:
        """Decrypts AES-256 payload back to a plain string."""
        if not ciphertext:
            return ""
        try:
            decrypted = self.cipher.decrypt(ciphertext.encode('utf-8'))
            return decrypted.decode('utf-8')
        except Exception as e:
            # Handle invalid tokens or rotated key errors safely
            return f"DECRYPTION_FAILED: {str(e)}"

# Singleton Instance 
aes_crypto = CryptoEngine()
