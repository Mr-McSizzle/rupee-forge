import os
import joblib

class RupeeForgeCategorizer:
    def __init__(self):
        """Loads the pre-trained Scikit-Learn NLP pipeline from disk."""
        model_path = os.path.join(os.path.dirname(__file__), 'rupeeforge_nlp_v1.joblib')
        try:
            self.model = joblib.load(model_path)
            self.is_trained = True
            print(f"Loaded Production NLP Categorizer: {model_path}")
        except Exception as e:
            print(f"WARNING: NLP joblib missing. Run train_categorizer.py -> {e}")
            self.is_trained = False
            self.model = None
            
    def categorize(self, description: str) -> str:
        if not self.is_trained or not self.model:
            return "GENERAL"
            
        try:
            prediction = self.model.predict([description])[0]
            return prediction
        except Exception:
            return "GENERAL"

# Singleton export
categorizer_instance = RupeeForgeCategorizer()

if __name__ == "__main__":
    print(categorizer_instance.categorize("Uber trip to the airport")) # Should be TRANSPORT (if trained on it) or fallback
    print(categorizer_instance.categorize("AWS_BILLING_CONSOLE")) # Should be B2B_SERVICES
