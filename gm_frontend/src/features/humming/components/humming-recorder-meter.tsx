import { LoaderCircle, Mic, Square } from 'lucide-react'

import type { RecorderState } from '../hooks/useAudioRecorder'
import { formatSeconds, MAX_HUMMING_SECONDS, MIN_HUMMING_SECONDS } from '../lib/humming-constants'

interface HummingRecorderMeterProps {
  state: RecorderState
  elapsed: number
  inputLevel: number
  disabled: boolean
  onRecordClick: () => void
}

export function HummingRecorderMeter({
  state,
  elapsed,
  inputLevel,
  disabled,
  onRecordClick,
}: HummingRecorderMeterProps) {
  const isRecording = state === 'recording'
  const progressPct = Math.min(100, (elapsed / MAX_HUMMING_SECONDS) * 100)
  const minimumPct = (MIN_HUMMING_SECONDS / MAX_HUMMING_SECONDS) * 100
  const preMinimumPct = Math.min(progressPct, minimumPct)
  const postMinimumPct = Math.max(0, progressPct - minimumPct)
  const progressColor = progressPct >= minimumPct ? 'bg-primary' : 'bg-primary/40'

  return (
    <div className="flex items-center gap-5">
      <button
        type="button"
        onClick={onRecordClick}
        disabled={disabled || state === 'requesting'}
        aria-label={isRecording ? 'Detener grabación' : 'Empezar a grabar'}
        className="relative flex h-20 w-20 shrink-0 items-center justify-center rounded-full bg-primary text-black transition-transform hover:scale-105 disabled:cursor-not-allowed disabled:opacity-50"
      >
        {isRecording && (
          <span
            className="pointer-events-none absolute inset-0 animate-ping rounded-full bg-primary/35"
            aria-hidden="true"
          />
        )}
        {state === 'requesting' ? (
          <LoaderCircle size={28} className="animate-spin" aria-hidden="true" />
        ) : isRecording ? (
          <Square size={24} fill="currentColor" aria-hidden="true" />
        ) : (
          <Mic size={30} aria-hidden="true" />
        )}
      </button>

      <div className="flex min-w-0 flex-1 flex-col gap-2">
        <h2 id="humming-recorder-title" className="text-lg font-semibold text-white">
          {isRecording ? 'Grabando… tararea tu melodía' : 'Graba tu tarareo'}
        </h2>
        <p className="text-xs text-muted">
          Tararea con «na-na» o «la-la» durante al menos {MIN_HUMMING_SECONDS} segundos.
        </p>
        <div
          className="relative h-2 overflow-hidden rounded-full bg-card-hover"
          role="progressbar"
          aria-label="Tiempo de grabación"
          aria-valuemin={0}
          aria-valuemax={MAX_HUMMING_SECONDS}
          aria-valuenow={Math.round(elapsed)}
        >
          <div
            className={`absolute inset-y-0 left-0 rounded-l-full ${progressColor} transition-all duration-100`}
            style={{ width: `${preMinimumPct}%` }}
          />
          <div
            className="absolute inset-y-0 rounded-r-full bg-primary transition-all duration-100"
            style={{ left: `${minimumPct}%`, width: `${postMinimumPct}%` }}
          />
          <div
            className="absolute inset-y-0 w-0.5 bg-white/40"
            style={{ left: `${minimumPct}%` }}
          />
        </div>
        <div className="flex justify-between text-xs text-muted">
          <span aria-live="polite" className="tabular-nums">
            {formatSeconds(elapsed)} / {formatSeconds(MAX_HUMMING_SECONDS)}
          </span>
          <span>Máximo {MAX_HUMMING_SECONDS} s</span>
        </div>
        <div className="flex items-center justify-between text-xs text-muted">
          <span>Nivel del micrófono</span>
          <span>{isRecording && inputLevel > 0.04 ? 'Audio detectado' : 'Listo para grabar'}</span>
        </div>
        <div
          className="h-1.5 overflow-hidden rounded-full bg-card-hover"
          role="progressbar"
          aria-label="Nivel del micrófono"
          aria-valuemin={0}
          aria-valuemax={1}
          aria-valuenow={inputLevel}
        >
          <div
            className="h-full rounded-full bg-success transition-[width] duration-100"
            style={{ width: `${inputLevel * 100}%` }}
          />
        </div>
      </div>
    </div>
  )
}
