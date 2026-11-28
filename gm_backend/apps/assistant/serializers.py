import os

from django.conf import settings
from rest_framework import serializers

MAX_MESSAGES = 12

ALLOWED_AUDIO_EXTENSIONS = {'.webm', '.ogg', '.wav', '.mp3', '.mp4', '.m4a'}
ALLOWED_AUDIO_MIME_TYPES = {
    'audio/webm',
    'audio/ogg',
    'audio/wav',
    'audio/mpeg',
    'audio/mp4',
    'audio/x-m4a',
}


class ChatMessageSerializer(serializers.Serializer):
    role = serializers.ChoiceField(choices=['user', 'assistant'])
    content = serializers.CharField(min_length=1, max_length=1000, trim_whitespace=True)


class AudioTranscriptionSerializer(serializers.Serializer):
    audio = serializers.FileField(required=True, allow_empty_file=False)

    def validate_audio(self, value):
        max_size = settings.AI_AUDIO_MAX_MB * 1024 * 1024
        if value.size > max_size:
            raise serializers.ValidationError(
                f'El audio no puede superar {settings.AI_AUDIO_MAX_MB} MB.'
            )

        extension = os.path.splitext(value.name or '')[1].lower()
        if extension not in ALLOWED_AUDIO_EXTENSIONS:
            raise serializers.ValidationError(
                'Formato de archivo no permitido. Usa WEBM, OGG, WAV, MP3, MP4 o M4A.'
            )

        content_type = (getattr(value, 'content_type', '') or '').split(';', 1)[0].strip().lower()
        if content_type not in ALLOWED_AUDIO_MIME_TYPES:
            raise serializers.ValidationError('Tipo MIME de audio no permitido.')

        return value


class ChatRequestSerializer(serializers.Serializer):
    messages = ChatMessageSerializer(many=True, allow_empty=False)
    page = serializers.CharField(max_length=100, required=False, allow_blank=True, default='')

    def validate_messages(self, value):
        if len(value) > MAX_MESSAGES:
            raise serializers.ValidationError(f'Máximo {MAX_MESSAGES} mensajes.')
        for index, message in enumerate(value):
            expected = 'user' if index % 2 == 0 else 'assistant'
            if message['role'] != expected:
                raise serializers.ValidationError(
                    'Los roles deben alternarse empezando por "user".'
                )
        if value[-1]['role'] != 'user':
            raise serializers.ValidationError('El último mensaje debe ser del usuario.')
        return value


class ChatActionSerializer(serializers.Serializer):
    label = serializers.CharField()
    route = serializers.CharField()


class ChatResponseSerializer(serializers.Serializer):
    reply = serializers.CharField()
    actions = ChatActionSerializer(many=True)
