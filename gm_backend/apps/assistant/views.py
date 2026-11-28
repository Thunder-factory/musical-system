from django.conf import settings
from rest_framework import status
from rest_framework.parsers import FormParser, MultiPartParser
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView

from apps.assistant.serializers import (
    AudioTranscriptionSerializer,
    ChatRequestSerializer,
    ChatResponseSerializer,
)
from apps.assistant.services.llm_client import (
    AssistantUnavailableError,
    AssistantUpstreamError,
    ask_assistant,
)
from apps.assistant.services.context import build_user_context
from apps.assistant.services.transcription import (
    TranscriptionRateLimitError,
    TranscriptionTimeoutError,
    TranscriptionUnavailableError,
    TranscriptionUpstreamError,
    transcribe_audio,
)


class AssistantChatView(APIView):
    """POST /api/assistant/chat/ — asistente de onboarding (no cobra créditos)."""

    permission_classes = [IsAuthenticated]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'assistant'

    def post(self, request):
        serializer = ChatRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        context = build_user_context(request.user, data['page'])
        try:
            result = ask_assistant([dict(m) for m in data['messages']], context)
        except AssistantUnavailableError:
            return Response({'detail': 'El asistente no está disponible.'},
                            status=status.HTTP_503_SERVICE_UNAVAILABLE)
        except AssistantUpstreamError:
            return Response({'detail': 'El asistente no pudo responder. Intenta de nuevo.'},
                            status=status.HTTP_502_BAD_GATEWAY)
        return Response(ChatResponseSerializer(result).data)


class AssistantTranscribeView(APIView):
    """POST /api/assistant/transcribe/ — convierte audio en texto."""

    permission_classes = [IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'assistant_transcription'

    def post(self, request):
        audio_file = request.FILES.get('audio')
        max_size = settings.AI_AUDIO_MAX_MB * 1024 * 1024
        if audio_file is not None and audio_file.size > max_size:
            return Response(
                {'detail': f'El audio no puede superar {settings.AI_AUDIO_MAX_MB} MB.'},
                status=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            )

        serializer = AudioTranscriptionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        try:
            text = transcribe_audio(serializer.validated_data['audio'])
        except TranscriptionUnavailableError:
            return Response(
                {'detail': 'La transcripción no está disponible.'},
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        except TranscriptionTimeoutError:
            return Response(
                {'detail': 'La transcripción tardó demasiado. Intenta de nuevo.'},
                status=status.HTTP_504_GATEWAY_TIMEOUT,
            )
        except TranscriptionRateLimitError:
            return Response(
                {'detail': 'El servicio de transcripción está temporalmente limitado.'},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )
        except TranscriptionUpstreamError:
            return Response(
                {'detail': 'No se pudo transcribir el audio. Intenta de nuevo.'},
                status=status.HTTP_502_BAD_GATEWAY,
            )

        return Response({'text': text})
