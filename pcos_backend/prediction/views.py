import numpy as np
from rest_framework.response import Response
from rest_framework.decorators import api_view
import joblib
import os
from django.conf import settings

MODEL_PATH = os.path.join(settings.BASE_DIR, 'prediction', 'pcos_final_model.pkl')


@api_view(['POST'])
def predict_pcos(request):
    try:
        bundle = joblib.load(MODEL_PATH)
        model = bundle["model"]

        data = request.data

        # --- INPUT FROM UI ---
        age = int(data.get('age'))
        height = float(data.get('height'))
        weight = float(data.get('weight'))

        cycle_length = int(data.get('cycle_length'))
        period_duration = int(data.get('period_duration'))
        period_regularity = data.get('period_regularity')

        weight_gain = int(data.get('weight_gain'))
        hair_growth = int(data.get('hair_growth'))
        skin_darkening = int(data.get('skin_darkening'))
        hair_loss = int(data.get('hair_loss'))
        acne = int(data.get('acne'))

        # --- FEATURE ENGINEERING ---
        bmi = weight / ((height / 100) ** 2)

        # IMPORTANT: match training logic
        period_regularity = 1 if period_regularity == "regular" else 0

        symptom_score = (
            hair_growth +
            skin_darkening +
            hair_loss +
            acne
        )

        cycle_irregular = 1 if cycle_length > 35 else 0

        # --- MODEL INPUT ---
        input_array = np.array([[
            age,
            bmi,
            period_regularity,
            cycle_length,
            period_duration,
            weight_gain,
            hair_growth,
            skin_darkening,
            hair_loss,
            acne,
            symptom_score,
            cycle_irregular
        ]])

        # --- ML PREDICTION ---
        probability = model.predict_proba(input_array)[0][1]
        prediction = 1 if probability >= 0.5 else 0

        # --- RISK LEVEL ---
        if probability < 0.3:
            risk_level = "Low"
            message = "Low risk of PCOS. Maintain healthy lifestyle."
        elif probability < 0.7:
            risk_level = "Moderate"
            message = "Moderate risk. Monitor symptoms."
        else:
            risk_level = "High"
            message = "High risk. Consider consulting a doctor."

        return Response({
            "prediction": prediction,
            "probability": float(probability),
            "risk_level": risk_level,
            "message": message
        })

    except Exception as e:
        return Response({"error": str(e)}, status=500)