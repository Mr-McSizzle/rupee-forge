import base64
import os
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from cryptography.hazmat.backends import default_backend
from cryptography.hazmat.primitives import padding

# In a real app, this should be an environment variable.
SECRET_KEY = os.getenv("ENCRYPTION_KEY", b"32_byte_long_secret_key_for_aes!")

if len(SECRET_KEY) != 32:
    if isinstance(SECRET_KEY, str):
        SECRET_KEY = SECRET_KEY.encode('utf-8')
    SECRET_KEY = SECRET_KEY.ljust(32, b'\0')[:32]

def encrypt_data(plain_text: str) -> str:
    """Encrypts a string using AES-256-CBC."""
    if not plain_text:
        return ""
        
    iv = os.urandom(16)
    cipher = Cipher(algorithms.AES(SECRET_KEY), modes.CBC(iv), backend=default_backend())
    encryptor = cipher.encryptor()
    
    padder = padding.PKCS7(128).padder()
    padded_data = padder.update(plain_text.encode('utf-8')) + padder.finalize()
    
    cipher_text = encryptor.update(padded_data) + encryptor.finalize()
    return base64.b64encode(iv + cipher_text).decode('utf-8')

def decrypt_data(cipher_text_b64: str) -> str:
    """Decrypts a base64 encoded AES-256-CBC encrypted string."""
    if not cipher_text_b64:
        return ""
        
    try:
        raw_data = base64.b64decode(cipher_text_b64)
        iv = raw_data[:16]
        cipher_text = raw_data[16:]
        
        cipher = Cipher(algorithms.AES(SECRET_KEY), modes.CBC(iv), backend=default_backend())
        decryptor = cipher.decryptor()
        
        padded_plain_text = decryptor.update(cipher_text) + decryptor.finalize()
        
        unpadder = padding.PKCS7(128).unpadder()
        plain_text = unpadder.update(padded_plain_text) + unpadder.finalize()
        return plain_text.decode('utf-8')
    except Exception as e:
        # In a real app, log the error
        return ""
