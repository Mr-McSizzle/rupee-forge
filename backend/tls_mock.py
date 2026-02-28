import ssl
import socket
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class MockTLSSession:
    """Mocks a secure TLS handshake for local microservice testing."""
    def __init__(self, host: str, port: int):
        self.host = host
        self.port = port
        self.is_secure = False

    def establish_secure_connection(self) -> bool:
        """Simulate establishing a secure connection."""
        logger.info(f"Initiating mock TLS handshake with {self.host}:{self.port}...")
        # Simulate standard TLS 1.3 handshake checks
        # In production this would use `ssl.create_default_context()` wrapping a socket
        self.is_secure = True
        logger.info(f"Mock TLS connection established securely: {self.is_secure}")
        return self.is_secure

    def get_mock_cert(self):
        """Returns a mock SSL certificate for verification."""
        if not self.is_secure:
            raise ssl.SSLError("Connection is not secured.")
        
        return {
            "subject": ((("commonName", self.host),),),
            "issuer": ((("commonName", "RupeeForge Mock Local CA"),),),
            "version": 3,
            "serialNumber": "1234567890ABCDEF",
            "notBefore": "Jan  1 00:00:00 2024 GMT",
            "notAfter": "Dec 31 23:59:59 2030 GMT",
        }

def make_secure_request_mock(url: str, data: dict) -> dict:
    """Wrapper to simulate a secure outgoing API request."""
    # Assuming URL parsed
    host = "mock-bank.rupeeforge.local"
    port = 443
    
    session = MockTLSSession(host, port)
    if session.establish_secure_connection():
        cert = session.get_mock_cert()
        logger.info(f"Verified cert from {cert['issuer'][0][0][1]}")
        # Process the request...
        return {"status": "success", "data": "Securely transmitted mock response"}
    else:
        raise ConnectionError("Failed to establish secure connection")
