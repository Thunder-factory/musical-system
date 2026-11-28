import { Mic, Upload } from 'lucide-react'

import { cn } from '../../../lib/cn'

export type HummingSourceMode = 'record' | 'upload'

interface HummingSourceSelectorProps {
  mode: HummingSourceMode
  disabled: boolean
  onChange: (mode: HummingSourceMode) => void
}

export default function HummingSourceSelector({
  mode,
  disabled,
  onChange,
}: HummingSourceSelectorProps) {
  return (
    <div
      className="grid grid-cols-2 rounded-xl border border-border bg-surface p-1"
      role="tablist"
      aria-label="Fuente del tarareo"
    >
      <button
        type="button"
        role="tab"
        aria-selected={mode === 'record'}
        disabled={disabled}
        onClick={() => onChange('record')}
        className={cn(
          'inline-flex h-10 items-center justify-center gap-2 rounded-lg px-3 text-sm font-medium transition-colors disabled:cursor-not-allowed disabled:opacity-50',
          mode === 'record'
            ? 'bg-primary text-black'
            : 'text-muted hover:bg-card-hover hover:text-white'
        )}
      >
        <Mic size={16} aria-hidden="true" />
        Grabar tarareo
      </button>
      <button
        type="button"
        role="tab"
        aria-selected={mode === 'upload'}
        disabled={disabled}
        onClick={() => onChange('upload')}
        className={cn(
          'inline-flex h-10 items-center justify-center gap-2 rounded-lg px-3 text-sm font-medium transition-colors disabled:cursor-not-allowed disabled:opacity-50',
          mode === 'upload'
            ? 'bg-primary text-black'
            : 'text-muted hover:bg-card-hover hover:text-white'
        )}
      >
        <Upload size={16} aria-hidden="true" />
        Subir archivo
      </button>
    </div>
  )
}
