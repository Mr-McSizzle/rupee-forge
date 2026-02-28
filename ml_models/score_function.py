from flask import Flask, request, jsonify
import joblib
import pandas as pd
import os

app = Flask(__name__)

# Simulates deploying to a Google Cloud Function memory space
MODEL_PATH = os.path.join(os.path.dirname(__file__), 'rupeeforge_cb_v1.joblib')
try:
    model = joblib.load(MODEL_PATH)
    print(f"Loaded strict RupeeForge Model: {MODEL_PATH}")
except Exception as e:
    print(f"WARNING: Model binary missing. Have you run train_xgboost.py? {e}")
    model = None

@app.route('/predict_score', methods=['POST'])
def predict_score():
    """
    Isolated serverless mock predicting the Forge Score via XGBoost inputs.
    """
    if not model:
        return jsonify({"error": "Model binary not found on serverless container."}), 500
        
    data = request.json
    try:
        req_df = pd.DataFrame([{
            'salary_credits': data.get('salary_credits', 1.0),
            'median_balance': data.get('median_balance', 50000.0),
            'emi_bounces': data.get('emi_bounces', 0.0),
            'cbdc_utilization': data.get('cbdc_utilization', 0.1)
        }])
        
        prediction = model.predict(req_df)[0]
        final_score = int(max(300, min(900, prediction)))
        
        return jsonify({
            "status": "SUCCESS",
            "model_version": "v1.0_xgboost_regressor",
            "predicted_score": final_score
        })
        
    except Exception as e:
        return jsonify({"error": str(e)}), 400

if __name__ == '__main__':
    # Cloud Function mock runs on a separate port from the primary FastAPI monolith
    app.run(host='0.0.0.0', port=5001)
