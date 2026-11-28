import { isAxiosError } from 'axios'

import client from '../../../lib/api-client'
import { ENDPOINTS } from '../../../lib/endpoints'
import type {
  AssistantChatRequest,
  AssistantChatResponse,
  AssistantTranscriptionResponse,
} from '../types/assistant.types'

/** Envía el historial al asistente y devuelve su respuesta con acciones. No cobra créditos. */
export async function sendAssistantChat(
  payload: AssistantChatRequest
): Promise<AssistantChatResponse> {
  const { data } = await client.post<AssistantChatResponse>(ENDPOINTS.assistant.chat, payload)
  return { reply: data.reply ?? '', actions: Array.isArray(data.actions) ? data.actions : [] }
}

/** Transcribe un audio sin alterar el flujo existente del chat. */
export async function transcribeAssistantAudio(file: File): Promise<string> {
  const form = new FormData()
  form.append('audio', file)
  const { data } = await client.post<AssistantTranscriptionResponse>(
    ENDPOINTS.assistant.transcribe,
    form,
    { headers: { 'Content-Type': 'multipart/form-data' } }
  )
  return data.text?.trim() ?? ''
}

/** Traduce errores del endpoint de transcripción a mensajes para el asistente. */
export function getAssistantTranscriptionErrorMessage(error: unknown): string {
  const status = isAxiosError(error) ? error.response?.status : undefined
  const detail = isAxiosError(error)
    ? (error.response?.data as { detail?: string } | undefined)?.detail
    : undefined
  if (status === 400) {
    return detail ?? 'El audio no tiene un formato válido.'
  }
  if (status === 413) {
    return 'El audio no puede superar 20 MB.'
  }
  if (status === 429) {
    return 'Has usado demasiadas transcripciones. Intenta de nuevo más tarde.'
  }
  if (status === 503) {
    return 'La transcripción no está disponible por ahora.'
  }
  if (status === 504) {
    return 'La transcripción tardó demasiado. Intenta de nuevo.'
  }
  return 'No se pudo transcribir el audio. Intenta de nuevo.'
}

/** Traduce un error HTTP del asistente a un mensaje para mostrar en el chat. */
export function getAssistantErrorMessage(error: unknown): string {
  const status = isAxiosError(error) ? error.response?.status : undefined
  if (status === 429) {
    return 'Hiciste muchas preguntas seguidas, espera un rato.'
  }
  if (status === 503) {
    return 'El asistente no está disponible por ahora.'
  }
  return 'No pude responder, intenta de nuevo.'
}

/** Indica si vale la pena ofrecer el botón de reintentar. */
export function isRetryableAssistantError(error: unknown): boolean {
  const status = isAxiosError(error) ? error.response?.status : undefined
  return status !== 429 && status !== 503 && status !== 400 && status !== 401
}
