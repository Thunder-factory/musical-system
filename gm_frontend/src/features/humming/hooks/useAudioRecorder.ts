import { useCallback, useEffect, useRef, useState } from 'react'

export type RecorderState = 'idle' | 'requesting' | 'recording' | 'recorded'

export interface Recording {
  file: File
  url: string
  seconds: number
}

const MIME_CANDIDATES: { mime: string; ext: string }[] = [
  { mime: 'audio/webm;codecs=opus', ext: 'webm' },
  { mime: 'audio/webm', ext: 'webm' },
  { mime: 'audio/ogg;codecs=opus', ext: 'ogg' },
  { mime: 'audio/mp4', ext: 'm4a' },
]

function pickMime(): { mime: string; ext: string } | null {
  if (typeof MediaRecorder === 'undefined') {
    return null
  }
  return MIME_CANDIDATES.find(({ mime }) => MediaRecorder.isTypeSupported(mime)) ?? null
}

export function useAudioRecorder(maxSeconds: number) {
  const [state, setState] = useState<RecorderState>('idle')
  const [elapsed, setElapsed] = useState(0)
  const [inputLevel, setInputLevel] = useState(0)
  const [recording, setRecording] = useState<Recording | null>(null)
  const [error, setError] = useState<string | null>(null)

  const recorderRef = useRef<MediaRecorder | null>(null)
  const streamRef = useRef<MediaStream | null>(null)
  const tickRef = useRef<ReturnType<typeof setInterval> | null>(null)
  const levelFrameRef = useRef<number | null>(null)
  const audioContextRef = useRef<AudioContext | null>(null)
  const analyserRef = useRef<AnalyserNode | null>(null)
  const startedAtRef = useRef(0)
  const urlRef = useRef<string | null>(null)

  const releaseStream = useCallback(() => {
    if (tickRef.current) {
      clearInterval(tickRef.current)
      tickRef.current = null
    }
    streamRef.current?.getTracks().forEach((track) => track.stop())
    streamRef.current = null
    if (levelFrameRef.current !== null) {
      cancelAnimationFrame(levelFrameRef.current)
      levelFrameRef.current = null
    }
    analyserRef.current = null
    if (audioContextRef.current) {
      void audioContextRef.current.close()
      audioContextRef.current = null
    }
    setInputLevel(0)
  }, [])

  const startInputMeter = useCallback((stream: MediaStream) => {
    if (typeof window === 'undefined' || !window.AudioContext) {
      return
    }

    const context = new window.AudioContext()
    const analyser = context.createAnalyser()
    analyser.fftSize = 256
    analyser.smoothingTimeConstant = 0.8
    context.createMediaStreamSource(stream).connect(analyser)
    audioContextRef.current = context
    analyserRef.current = analyser
    void context.resume().catch(() => undefined)

    const data = new Uint8Array(analyser.fftSize)
    const updateLevel = () => {
      analyser.getByteTimeDomainData(data)
      let sum = 0
      for (const sample of data) {
        const normalized = (sample - 128) / 128
        sum += normalized * normalized
      }
      setInputLevel(Math.min(1, Math.sqrt(sum / data.length) * 4))
      levelFrameRef.current = requestAnimationFrame(updateLevel)
    }
    updateLevel()
  }, [])

  const revokeUrl = useCallback(() => {
    if (urlRef.current) {
      URL.revokeObjectURL(urlRef.current)
      urlRef.current = null
    }
  }, [])

  const stop = useCallback(() => {
    if (recorderRef.current?.state === 'recording') {
      recorderRef.current.stop()
    }
  }, [])

  const start = useCallback(async () => {
    const format = pickMime()
    if (!format || !navigator.mediaDevices?.getUserMedia) {
      setError('Tu navegador no permite grabar audio. Puedes subir un archivo en su lugar.')
      return
    }

    setError(null)
    setState('requesting')
    let stream: MediaStream
    try {
      stream = await navigator.mediaDevices.getUserMedia({
        audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: true },
      })
    } catch {
      setState('idle')
      setError('No pudimos acceder al micrófono. Revisa los permisos del navegador.')
      return
    }

    revokeUrl()
    setRecording(null)
    streamRef.current = stream
    startInputMeter(stream)
    const chunks: Blob[] = []
    const recorder = new MediaRecorder(stream, { mimeType: format.mime })
    recorderRef.current = recorder

    recorder.ondataavailable = (event) => {
      if (event.data.size > 0) {
        chunks.push(event.data)
      }
    }
    recorder.onstop = () => {
      releaseStream()
      const seconds = (performance.now() - startedAtRef.current) / 1000
      const blob = new Blob(chunks, { type: format.mime.split(';')[0] })
      const file = new File([blob], `tarareo.${format.ext}`, { type: blob.type })
      const url = URL.createObjectURL(blob)
      urlRef.current = url
      setElapsed(Math.min(seconds, maxSeconds))
      setRecording({ file, url, seconds })
      setState('recorded')
    }

    startedAtRef.current = performance.now()
    setElapsed(0)
    recorder.start()
    setState('recording')
    tickRef.current = setInterval(() => {
      const seconds = (performance.now() - startedAtRef.current) / 1000
      setElapsed(seconds)
      if (seconds >= maxSeconds) {
        stop()
      }
    }, 100)
  }, [maxSeconds, releaseStream, revokeUrl, startInputMeter, stop])

  const reset = useCallback(() => {
    stop()
    releaseStream()
    revokeUrl()
    setRecording(null)
    setElapsed(0)
    setInputLevel(0)
    setError(null)
    setState('idle')
  }, [releaseStream, revokeUrl, stop])

  useEffect(
    () => () => {
      if (recorderRef.current?.state === 'recording') {
        recorderRef.current.onstop = null
        recorderRef.current.stop()
      }
      releaseStream()
      revokeUrl()
    },
    [releaseStream, revokeUrl]
  )

  return { state, elapsed, inputLevel, recording, error, start, stop, reset }
}
