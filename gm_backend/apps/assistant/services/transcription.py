"""Transcripción de audio para los comandos de voz del asistente."""

import httpx
from django.conf import settings


class TranscriptionUnavailableError(Exception):
    """La transcripción no está configurada o no está disponible."""


class TranscriptionTimeoutError(Exception):
    """Groq no respondió dentro del tiempo permitido."""


class TranscriptionRateLimitError(Exception):
    """Groq rechazó temporalmente la solicitud por límite de uso."""


class TranscriptionUpstreamError(Exception):
    """Groq respondió con un error o una respuesta inválida."""


def transcribe_audio(audio_file) -> str:
    """Transcribe un archivo de audio usando Groq Whisper.

    El archivo se lee en memoria y se envía directamente a Groq. Este servicio
    no persiste el audio y no interactúa con el flujo de conversación de Claude.
    """
    api_key = settings.GROQ_API_KEY
    if not api_key:
        raise TranscriptionUnavailableError('GROQ_API_KEY no está configurada.')

    if not getattr(audio_file, 'size', 0):
        raise TranscriptionUpstreamError('El archivo de audio está vacío.')

    filename = getattr(audio_file, 'name', None) or 'audio.webm'
    content_type = (getattr(audio_file, 'content_type', None) or 'application/octet-stream')
    content_type = content_type.split(';', 1)[0].strip().lower()
    data = {
        'model': settings.GROQ_MODEL,
        'response_format': 'text',
    }
    language = settings.GROQ_LANGUAGE.strip()
    if language and language.lower() != 'auto':
        data['language'] = language

    url = f"{settings.GROQ_BASE_URL.rstrip('/')}/audio/transcriptions"
    try:
        audio_file.seek(0)
    except (AttributeError, OSError) as exc:
        raise TranscriptionUpstreamError('No se pudo leer el archivo de audio.') from exc
    files = {'file': (filename, audio_file, content_type)}

    try:
        response = httpx.post(
            url,
            headers={'Authorization': f'Bearer {api_key}'},
            data=data,
            files=files,
            timeout=settings.AI_TRANSCRIPTION_TIMEOUT_SECONDS,
        )
        if response.status_code == 429:
            raise TranscriptionRateLimitError()
        response.raise_for_status()
    except httpx.TimeoutException as exc:
        raise TranscriptionTimeoutError() from exc
    except TranscriptionRateLimitError:
        raise
    except httpx.HTTPError as exc:
        raise TranscriptionUpstreamError('Groq rechazó la transcripción.') from exc

    text = response.text.strip()
    if not text:
        raise TranscriptionUpstreamError('Groq devolvió una transcripción vacía.')
    return text
