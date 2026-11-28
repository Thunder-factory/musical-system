import { Mic, SendHorizontal, Square } from 'lucide-react'
import { useEffect, useRef, useState, type FormEvent, type Ref } from 'react'
import { useLocation } from 'react-router-dom'

import { Button } from '../../../components/ui'
import { useAudioRecorder } from '../../humming/hooks/useAudioRecorder'
import { MAX_CONTENT } from '../lib/build-history'
import {
  getAssistantTranscriptionErrorMessage,
  transcribeAssistantAudio,
} from '../api/assistant.api'
import { useAssistantStore } from '../store/assistant.store'

interface AssistantInputProps {
  inputRef: Ref<HTMLInputElement>
}

const MAX_ASSISTANT_RECORDING_SECONDS = 60

/** Campo de pregunta con botón de enviar (deshabilitado mientras responde). */
export default function AssistantInput({ inputRef }: AssistantInputProps) {
  const { pathname } = useLocation()
  const send = useAssistantStore((s) => s.send)
  const typing = useAssistantStore((s) => s.typing)
  const [text, setText] = useState('')
  const [voiceError, setVoiceError] = useState<string | null>(null)
  const [transcribing, setTranscribing] = useState(false)
  const {
    state: recorderState,
    recording,
    error: recorderError,
    start: startRecording,
    stop: stopRecording,
    reset: resetRecording,
  } = useAudioRecorder(MAX_ASSISTANT_RECORDING_SECONDS)
  const processedFileRef = useRef<File | null>(null)
  const isRecording = recorderState === 'recording'
  const voiceBusy = typing || transcribing || recorderState === 'requesting'
  const canSend = text.trim().length > 0 && !voiceBusy
  const visibleVoiceError = voiceError ?? recorderError

  useEffect(() => {
    const recordedFile = recording?.file
    if (
      recorderState !== 'recorded' ||
      !recordedFile ||
      processedFileRef.current === recordedFile
    ) {
      return
    }
    const file: File = recordedFile
    processedFileRef.current = file
    let active = true

    async function transcribeAndSend() {
      setTranscribing(true)
      setVoiceError(null)
      try {
        const transcript = await transcribeAssistantAudio(file)
        if (!transcript) {
          throw new Error('empty-transcription')
        }
        if (active) {
          await send(transcript, pathname, 'voice')
        }
      } catch (error) {
        if (active) {
          setVoiceError(
            error instanceof Error && error.message === 'empty-transcription'
              ? 'No se detectó voz en el audio.'
              : getAssistantTranscriptionErrorMessage(error)
          )
        }
      } finally {
        if (active) {
          setTranscribing(false)
          resetRecording()
        }
      }
    }

    void transcribeAndSend()
    return () => {
      active = false
    }
  }, [pathname, recorderState, recording, resetRecording, send])

  function handleVoiceClick() {
    setVoiceError(null)
    if (isRecording) {
      stopRecording()
      return
    }
    processedFileRef.current = null
    void startRecording()
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    if (!canSend) {
      return
    }
    void send(text, pathname)
    setText('')
  }

  return (
    <div className="border-t border-border p-3">
      {visibleVoiceError && (
        <p className="mb-2 text-xs text-error" role="alert">
          {visibleVoiceError}
        </p>
      )}
      <form onSubmit={handleSubmit} className="relative">
        <label htmlFor="assistant-input" className="sr-only">
          Escribe tu pregunta
        </label>
        <input
          id="assistant-input"
          ref={inputRef}
          value={text}
          onChange={(event) => setText(event.target.value)}
          maxLength={MAX_CONTENT}
          autoComplete="off"
          disabled={voiceBusy}
          placeholder={isRecording ? 'Grabando… pulsa para detener' : 'Pregúntame lo que quieras…'}
          className="h-11 w-full rounded-xl border border-border-strong bg-card px-3 pr-[5.75rem] text-sm text-white placeholder:text-muted focus:border-primary focus:outline-none focus:ring-1 focus:ring-primary"
        />
        <Button
          type="button"
          size="md"
          variant={isRecording ? 'danger' : 'ghost'}
          disabled={typing || transcribing}
          loading={recorderState === 'requesting' || transcribing}
          aria-label={isRecording ? 'Detener grabación' : 'Usar comandos de voz'}
          title={isRecording ? 'Detener grabación' : 'Usar comandos de voz'}
          className="absolute right-11 top-1/2 h-8 w-8 -translate-y-1/2 gap-0 px-0 [&>span:last-child]:hidden"
          leftIcon={
            isRecording ? (
              <Square size={15} fill="currentColor" aria-hidden="true" />
            ) : (
              <Mic size={17} aria-hidden="true" />
            )
          }
          onClick={handleVoiceClick}
        />
        <Button
          type="submit"
          size="md"
          disabled={!canSend}
          loading={typing}
          aria-label="Enviar pregunta"
          className="absolute right-1 top-1/2 h-8 w-8 -translate-y-1/2 gap-0 px-0 [&>span:last-child]:hidden"
          leftIcon={typing ? undefined : <SendHorizontal size={16} aria-hidden="true" />}
        />
      </form>
    </div>
  )
}
