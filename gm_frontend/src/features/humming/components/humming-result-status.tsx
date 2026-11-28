import type { HummingJob } from '../api/humming.api'

export default function HummingResultStatus({ job }: { job: HummingJob }) {
  if (job.status === 'failed') {
    return (
      <div
        className="flex flex-col gap-1 rounded-xl border border-error-border bg-error-soft px-4 py-4"
        role="alert"
      >
        <p className="text-sm font-semibold text-white">
          Error al crear canciones con este tarareo
        </p>
        <p className="text-sm text-white/80">{job.error_message ?? 'Intenta grabarlo de nuevo.'}</p>
        <p className="text-xs text-muted">No se descontaron créditos.</p>
      </div>
    )
  }

  /*
  if (job.status === 'completed') {
    return (
      <div
        className="flex items-center gap-2 rounded-lg border border-success/30 bg-success-soft px-3 py-2 text-sm font-medium text-success"
        role="status"
      >
        <span aria-hidden="true">✓</span>
        {STATUS_LABELS.completed}: tus melodías están listas para escuchar.
      </div>
    )
  }
  */

  return null
}
