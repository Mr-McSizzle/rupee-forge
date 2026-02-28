import numpy as np
import random
from typing import List

class FraudDetectionModel:
    """
    Simulates an ML pipeline detecting high-probability CBDC Fraud.
    Analyzes rapid sequence transactions, impossible geo-velocity, and extreme deviations
    from the historical median.
    """
    def __init__(self):
        # In production this would load a serialized IsolationForest or AutoEncoder from S3.
        self.is_loaded = True

    def evaluate_wallet_risk(self, recent_transactions: List[dict], user_median_spend: float) -> dict:
        """
        Receives an array of the last 24hrs of ledger traffic. 
        Returns True for Fraud if strict anomaly boundaries are breached.
        """
        if not recent_transactions:
             return {"is_fraudulent": False, "risk_score": 0.0, "flags": []}
             
        flags = []
        total_amount = sum([tx.get('amount', 0) for tx in recent_transactions])
        tx_count = len(recent_transactions)
        
        # 1. Velocity Check (e.g. 10+ transactions within a very narrow window)
        if tx_count >= 10:
             flags.append("HIGH_VELOCITY_CLUSTER")
             
        # 2. Extreme Deviation Check (>5x higher than normal daily median)
        if total_amount > (user_median_spend * 5) and total_amount > 50000:
             flags.append("EXTREME_MEDIAN_DEVIATION")
             
        # 3. Micro-Structuring Check (e.g. transferring ₹1,999 rapidly precisely below the ₹2,000 threshold)
        structuring_count = sum(1 for tx in recent_transactions if 1900 < tx.get('amount', 0) < 2000)
        if structuring_count >= 3:
             flags.append("THRESHOLD_STRUCTURING_DETECTED")
             
        # Calculate Risk Map (0 to 1.0)
        risk_score = min(1.0, (len(flags) * 0.35) + (random.uniform(0, 0.1)))
        
        # Trigger explicit Fraud Lock if Risk > 85%
        is_fraudulent = risk_score >= 0.85
        
        return {
            "is_fraudulent": is_fraudulent,
            "risk_score": round(risk_score, 2),
            "flags": flags
        }

# Singleton wrapper
fraud_detector = FraudDetectionModel()
