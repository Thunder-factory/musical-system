import { useRef, useState, type ChangeEvent, type DragEvent } from 'react'
import { Info, Video } from 'lucide-react'

import { Button } from '../../../components/ui'
import { cn } from '../../../lib/cn'
import {
  FACESWAP_MAX_SECONDS,
  FACESWAP_MAX_VIDEO_MB,
  formatClipDuration,
} from '../types/faceswap.types'
import { formatFileSize } from './faceswap-ui'
import { VIDEO_ACCEPT, validateClip } from './faceswap-validation'

interface Props {
  file: File | null
  previewUrl: string | null
  onChange: (file: File | null) => void
  disabled?: boolean
}

export default function ClipUploader({ file, previewUrl, onChange, disabled = false }: Props) {
  const inputRef = useRef<HTMLInputElement>(null)
  const [duration, setDuration] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [reading, setReading] = useState(false)
  const [dragging, setDragging] = useState(false)

  async function handle(next: File | undefined) {
    if (!next) {
      return
    }
    setReading(true)
    const result = await validateClip(next)
    setReading(false)
    setError(result.error)
    setDuration(result.duration)
    if (result.error) {
      onChange(null)
      return
    }
    onChange(next)
  }

  function onInput(e: ChangeEvent<HTMLInputElement>) {
    const next = e.target.files?.[0]
    e.target.value = ''
    void handle(next)
  }

  function onDrop(e: DragEvent<HTMLButtonElement>) {
    e.preventDefault()
    setDragging(false)
    void handle(e.dataTransfer.files[0])
  }

  return (
    <div className="flex flex-col gap-3">
      {file && previewUrl ? (
        <div className="flex items-center gap-3 rounded-xl bg-card-hover p-3">
          <video
            src={previewUrl}
            muted
            playsInline
            className="h-20 w-14 shrink-0 rounded-md bg-surface object-cover"
          />
          <div className="min-w-0 flex-1">
            <p className="truncate text-sm font-medium text-white">{file.name}</p>
            <p className="text-xs text-muted">
              {duration != null ? formatClipDuration(duration) : '—'} · {formatFileSize(file.size)}
            </p>
          </div>
          <Button
            variant="ghost"
            size="sm"
            disabled={disabled}
            onClick={() => inputRef.current?.click()}
          >
            Cambiar clip
          </Button>
        </div>
      ) : (
        <button
          type="button"
          disabled={disabled || reading}
          onClick={() => inputRef.current?.click()}
          onDragOver={(e) => {
            e.preventDefault()
            setDragging(true)
          }}
          onDragLeave={() => setDragging(false)}
          onDrop={onDrop}
          className={cn(
            'flex flex-col items-center gap-2 rounded-xl border-2 border-dashed px-4 py-6 text-center transition-colors disabled:cursor-not-allowed disabled:opacity-60',
            dragging
              ? 'border-primary bg-primary-soft'
              : 'border-border-strong hover:border-primary'
          )}
        >
          <Video size={26} className="text-primary" aria-hidden="true" />
          <span className="text-sm font-medium text-white">
            {reading ? 'Leyendo video…' : 'Arrastra tu clip aquí o selecciona desde tu equipo'}
          </span>
          <span className="text-xs text-muted">
            MP4, MOV o WEBM · máx. {FACESWAP_MAX_SECONDS} s y {FACESWAP_MAX_VIDEO_MB} MB
          </span>
        </button>
      )}
      <input
        ref={inputRef}
        type="file"
        accept={VIDEO_ACCEPT}
        className="hidden"
        onChange={onInput}
      />
      {error && (
        <p className="px-1 text-xs text-error" role="alert">
          {error}
        </p>
      )}
      <p className="flex items-center gap-1.5 text-xs text-muted">
        <Info size={13} aria-hidden="true" />
        Debajo puedes elegir a qué persona cambiarle la cara.
      </p>
    </div>
  )
}
