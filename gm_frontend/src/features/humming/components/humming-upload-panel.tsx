import { useState, type ChangeEvent, type DragEvent, type RefObject } from 'react'
import { Upload } from 'lucide-react'

import { cn } from '../../../lib/cn'

interface HummingUploadPanelProps {
  inputRef: RefObject<HTMLInputElement | null>
  disabled: boolean
  onFileChange: (event: ChangeEvent<HTMLInputElement>) => void
  onFileDrop: (file: File) => void
}

export default function HummingUploadPanel({
  inputRef,
  disabled,
  onFileChange,
  onFileDrop,
}: HummingUploadPanelProps) {
  const [dragging, setDragging] = useState(false)

  function handleDrop(event: DragEvent<HTMLButtonElement>) {
    event.preventDefault()
    setDragging(false)
    const file = event.dataTransfer.files[0]
    if (file) {
      onFileDrop(file)
    }
  }

  return (
    <div>
      <button
        type="button"
        disabled={disabled}
        onClick={() => inputRef.current?.click()}
        onDragOver={(event) => {
          event.preventDefault()
          setDragging(true)
        }}
        onDragLeave={() => setDragging(false)}
        onDrop={handleDrop}
        aria-label="Subir un archivo de audio"
        className={cn(
          'flex w-full flex-col items-center gap-2.5 rounded-xl border-2 border-dashed px-4 py-6 text-center transition-colors disabled:cursor-not-allowed disabled:opacity-60',
          dragging
            ? 'border-primary bg-primary-soft'
            : 'border-border-strong bg-surface hover:border-primary'
        )}
      >
        <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-primary-soft text-primary">
          <Upload size={22} aria-hidden="true" />
        </span>
        <span className="text-sm font-medium text-white">
          Arrastra tu audio aquí o{' '}
          <span className="text-primary">selecciónalo desde tu equipo</span>
        </span>
        <span className="text-xs text-muted">Formatos de audio comunes · máximo 30 segundos</span>
      </button>
      <input
        ref={inputRef}
        type="file"
        accept="audio/*,.webm,.ogg,.m4a,.mp4,.mp3,.wav,.aac,.flac"
        onChange={onFileChange}
        className="sr-only"
        id="humming-file"
        disabled={disabled}
      />
    </div>
  )
}
