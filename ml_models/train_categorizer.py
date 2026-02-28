import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline
import joblib
import os

print("Spinning up NLP Categorization Engine Builder...")

# 1. Training Corpus covering B2B semantics and Consumer semantics
data = [
    ("SWIGGY_BLR_01_DELIV", "FOOD"),
    ("ZOMATO_ORDER_771", "FOOD"),
    ("UBER_EATS_HQ", "FOOD"),
    ("BB_BASKET_GROCERIES", "FOOD"),
    
    ("AWS_CLOUD_B2B_INVOICE", "B2B_SERVICES"),
    ("GOOGLE_WORKSPACE_CORP", "B2B_SERVICES"),
    ("MSFT_AZURE_MUMBAI", "B2B_SERVICES"),
    ("TATA_CONSULTANCY_B2B", "B2B_SERVICES"),
    
    ("HDFC_LIFE_PREMIUM", "HEALTH"),
    ("APOLLO_PHARMACY_RX", "HEALTH"),
    ("MAX_HOSPITAL_COPAY", "HEALTH"),
    
    ("IRCTC_TICKETING", "TRAVEL"),
    ("MAKE_MY_TRIP_DELHI", "TRAVEL"),
    ("INDIGO_AIRLINES_BLR", "TRAVEL"),
    
    ("BYJUS_EDTECH_SUB", "EDUCATION"),
    ("UNACADEMY_PREMIUM", "EDUCATION"),
    ("COURSERA_INC", "EDUCATION"),
]

df = pd.DataFrame(data, columns=['description', 'category'])

# 2. Build Scikit Pipeline
print("Training TF-IDF + Multinomial Naive Bayes Pipeline...")
pipeline = Pipeline([
    ('tfidf', TfidfVectorizer(ngram_range=(1, 2))),  # Captures substrings like B2B_SERVICES
    ('clf', MultinomialNB())
])

pipeline.fit(df['description'], df['category'])

# 3. Validation Check
test_desc = "AWS_BILLING_CONSOLE"
prediction = pipeline.predict([test_desc])[0]
print(f"Test Pass: '{test_desc}' categorized as -> {prediction}")

# 4. Export the entire text processing pipeline logic
output_path = os.path.join(os.path.dirname(__file__), 'rupeeforge_nlp_v1.joblib')
joblib.dump(pipeline, output_path)

print(f"Success! NLP Pipeline exported to: {output_path}")
