import xgboost as xgb
import numpy as np
import pandas as pd

class RupeeForgeCreditModel:
    def __init__(self):
        # We use a Regressor to output a continuous score between 300 and 900
        self.model = xgb.XGBRegressor(objective='reg:squarederror', n_estimators=50, max_depth=3)
        self.is_trained = False
        self._bootstrap_mock_data()
        
    def _bootstrap_mock_data(self):
        """Generates synthetic matrix on init to train the model locally."""
        np.random.seed(42)
        samples = 1000
        
        # Features
        salary_freq = np.random.randint(1, 4, samples) # 1=Irregular, 2=Biweekly, 3=Monthly
        emi_consistency = np.random.uniform(0.1, 1.0, samples) # Percentage of on-time payments
        volatility = np.random.uniform(0.0, 1.0, samples) # High variance in spending
        savings_rate = np.random.uniform(0.0, 0.4, samples) # Savings percentage
        e_rupee_usage = np.random.uniform(0.0, 0.8, samples) # CBDC preference 
        ai_patterns = np.random.uniform(-1.0, 1.0, samples) # Insights Engine Mock
        
        X = pd.DataFrame({
            'salary_freq': salary_freq,
            'emi_consistency': emi_consistency,
            'volatility': volatility,
            'savings_rate': savings_rate,
            'e_rupee_usage': e_rupee_usage,
            'ai_patterns': ai_patterns
        })
        
        # Mock Label formula logic (perfect user = 900, terrible user = 300)
        y = (
            300 + 
            (salary_freq * 30) +
            (emi_consistency * 150) - 
            (volatility * 100) + 
            (savings_rate * 200) + 
            (e_rupee_usage * 100) + 
            (ai_patterns * 50)
        )
        # Cap labels between bounds
        y = np.clip(y, 300, 900)
        
        self.model.fit(X, y)
        self.is_trained = True
        
    def predict_score(self, features: dict) -> int:
        """
        Takes dynamic User features and evaluates them against the trained XGBoost model.
        """
        if not self.is_trained:
             return 650
             
        df = pd.DataFrame([{
            'salary_freq': features.get('salary_freq', 2),
            'emi_consistency': features.get('emi_consistency', 0.5),
            'volatility': features.get('volatility', 0.5),
            'savings_rate': features.get('savings_rate', 0.1),
            'e_rupee_usage': features.get('e_rupee_usage', 0.1),
            'ai_patterns': features.get('ai_patterns', 0.0)
        }])
        
        score = self.model.predict(df)[0]
        return int(np.clip(score, 300, 900))

if __name__ == "__main__":
    # Test the model
    model = RupeeForgeCreditModel()
    mock_user = {
        'salary_freq': 3,
        'emi_consistency': 0.95,
        'volatility': 0.1,
        'savings_rate': 0.25,
        'e_rupee_usage': 0.5,
        'ai_patterns': 0.8
    }
    score = model.predict_score(mock_user)
    print(f"Test Score: {score}")
