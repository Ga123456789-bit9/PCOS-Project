from rest_framework.decorators import api_view
from rest_framework.response import Response
from .models import UserProfile
from .serializers import SignupSerializer
from cycle.models import CycleData, DailyLog

@api_view(['POST'])
def signup(request):
    email = request.data.get('email')

    if UserProfile.objects.filter(email=email).exists():
        return Response({"error": "Email already exists"}, status=400)

    serializer = SignupSerializer(data=request.data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "User created"}, status=201)

    return Response(serializer.errors, status=400)


@api_view(['POST'])
def save_baseline(request):
    try:
        email = request.data.get("email")

        if not email:
            return Response({"error": "Email required"}, status=400)

        try:
            user = UserProfile.objects.get(email=email)
        except UserProfile.DoesNotExist:
            return Response({"error": "User not found"}, status=404)

        # update baseline data
        user.age = request.data.get("age")
        user.height = request.data.get("height")
        user.weight = request.data.get("weight")

        user.save()

        return Response({"message": "Baseline saved"}, status=200)

    except Exception as e:
        return Response({"error": str(e)}, status=500)