import { useEffect, useState } from 'react'

export function useHummingUploadDuration(audioUrl: string | null) {
  const [duration, setDuration] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    setDuration(null)
    setError(null)
    if (!audioUrl) {
      return
    }

    const audio = new Audio()
    audio.preload = 'metadata'
    audio.onloadedmetadata = () => {
      if (Number.isFinite(audio.duration)) {
        setDuration(audio.duration)
      } else {
        setError('No pudimos detectar la duración de este audio.')
      }
    }
    audio.onerror = () => setError('No pudimos leer este archivo de audio.')
    audio.src = audioUrl

    return () => {
      audio.onloadedmetadata = null
      audio.onerror = null
      audio.src = ''
    }
  }, [audioUrl])

  return { duration, error }
}
