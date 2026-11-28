import { ArrowRight, LoaderCircle } from 'lucide-react'

import { Badge, type BadgeVariant } from '../../../components/ui'
import { cn } from '../../../lib/cn'
import type { HummingJob } from '../api/humming.api'
import { STATUS_LABELS, styleLabel } from '../lib/humming-constants'

interface HummingHistoryItemProps {
  job: HummingJob
  active: boolean
  onSelect: (id: string) => void
}

function statusVariant(status: string): BadgeVariant {
  if (status === 'completed') {
    return 'success'
  }
  if (status === 'failed') {
    return 'error'
  }
  return 'warning'
}

function isProcessing(status: HummingJob['status']) {
  return status === 'queued' || status === 'processing'
}

export default function HummingHistoryItem({ job, active, onSelect }: HummingHistoryItemProps) {
  const processing = isProcessing(job.status)
  const progress = Math.min(100, Math.max(0, job.progress))
  const title = job.title || (job.metadata.estilo ? styleLabel(job.metadata.estilo) : 'Tarareo')

  return (
    <li>
      <button
        type="button"
        onClick={() => onSelect(job.id)}
        aria-current={active ? 'true' : undefined}
        className={cn(
          'flex w-full flex-col gap-2 rounded-xl border px-4 py-3 text-left transition-colors',
          active
            ? 'border-primary bg-primary-soft shadow-[0_0_0_1px_var(--color-primary)]'
            : 'border-transparent bg-card-hover hover:border-border-strong'
        )}
      >
        <div className="flex items-center justify-between gap-3">
          <div className="min-w-0">
            <p className="truncate text-sm font-medium text-white">{title}</p>
            <p className="text-xs text-muted">{new Date(job.created_at).toLocaleString()}</p>
          </div>
          <Badge variant={statusVariant(job.status)}>
            {STATUS_LABELS[job.status] ?? job.status}
          </Badge>
        </div>

        {processing && (
          <div className="flex items-center gap-2">
            <LoaderCircle
              size={13}
              className="shrink-0 animate-spin text-primary"
              aria-hidden="true"
            />
            <div className="h-1.5 flex-1 overflow-hidden rounded-full bg-card">
              <div
                className="h-full rounded-full bg-primary transition-[width] duration-300"
                style={{ width: `${progress}%` }}
              />
            </div>
            <span className="shrink-0 text-[11px] tabular-nums text-muted">{progress}%</span>
          </div>
        )}

        <span className="inline-flex items-center gap-1 text-xs font-semibold text-primary">
          Ver resultado <ArrowRight size={13} aria-hidden="true" />
        </span>
      </button>
    </li>
  )
}
