import { FileAudio, LoaderCircle } from 'lucide-react'
import { Link } from 'react-router-dom'

import { Button, Input } from '../../../components/ui'
import { HUMMING_CREDIT_COST } from '../lib/humming-constants'

interface HummingSubmitSummaryProps {
  sourceName: string | null
  durationSeconds: number | null
  durationPending: boolean
  durationError: string | null
  minimumSeconds: number
  maximumSeconds: number
  title: string
  disabled: boolean
  sending: boolean
  canSubmit: boolean
  errorMessage: string | null
  noCredits: boolean
  onTitleChange: (value: string) => void
  onSubmit: () => void
}

function formatDuration(seconds: number) {
  const whole = Math.floor(seconds)
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}

export default function HummingSubmitSummary({
  sourceName,
  durationSeconds,
  durationPending,
  durationError,
  minimumSeconds,
  maximumSeconds,
  title,
  disabled,
  sending,
  canSubmit,
  errorMessage,
  noCredits,
  onTitleChange,
  onSubmit,
}: HummingSubmitSummaryProps) {
  const tooShort = durationSeconds !== null && durationSeconds < minimumSeconds
  const tooLong = durationSeconds !== null && durationSeconds > maximumSeconds

  return (
    <section className="flex flex-col gap-3 rounded-xl border border-border bg-surface p-4">
      <div className="flex items-start gap-3">
        <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-primary-soft text-primary">
          <FileAudio size={17} aria-hidden="true" />
        </div>
        <div className="min-w-0 flex-1">
          <p className="text-xs font-semibold uppercase tracking-wide text-muted">Audio listo</p>
          <p className="truncate text-sm font-medium text-white">
            {sourceName ?? 'Selecciona o graba un audio para comenzar'}
          </p>
          <p className="mt-0.5 text-xs text-muted">
            Duración:{' '}
            {durationPending ? (
              <span className="inline-flex items-center gap-1">
                <LoaderCircle size={12} className="animate-spin" aria-hidden="true" /> Detectando…
              </span>
            ) : durationSeconds !== null ? (
              formatDuration(durationSeconds)
            ) : (
              '—'
            )}
          </p>
        </div>
      </div>

      <div className="flex flex-col gap-3 sm:flex-row">
        <Input
          id="humming-title"
          aria-label="Título (opcional)"
          value={title}
          onChange={(event) => onTitleChange(event.target.value)}
          maxLength={200}
          placeholder="Título (opcional)"
          disabled={disabled || sending}
          className="flex-1"
        />
        <Button
          onClick={onSubmit}
          disabled={!canSubmit || disabled}
          loading={sending}
          costCredits={HUMMING_CREDIT_COST}
        >
          Crear melodías
        </Button>
      </div>

      {durationError && <p className="text-xs text-error">{durationError}</p>}
      {tooShort && (
        <p className="text-xs text-warning">
          El audio debe durar al menos {minimumSeconds} segundos.
        </p>
      )}
      {tooLong && (
        <p className="text-xs text-warning">
          El audio no puede superar los {maximumSeconds} segundos.
        </p>
      )}
      {errorMessage && (
        <p className="text-sm text-error" role="alert">
          {errorMessage}{' '}
          {noCredits && (
            <Link to="/payments" className="font-semibold text-primary underline">
              Recargar créditos
            </Link>
          )}
        </p>
      )}
    </section>
  )
}
