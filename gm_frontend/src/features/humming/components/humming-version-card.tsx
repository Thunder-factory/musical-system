import { Check, Download, LoaderCircle, Music2, Pause, Play } from 'lucide-react'

import { Badge, Button } from '../../../components/ui'
import { cn } from '../../../lib/cn'
import type { HummingJob, HummingVersion } from '../api/humming.api'
import { styleLabel } from '../lib/humming-constants'
import SimilarityBadge from './similarity-badge'

interface HummingVersionCardProps {
  job: HummingJob
  version: HummingVersion
  playing: boolean
  choosing: boolean
  onPlay: () => void
  onChoose: () => void
}

export function HummingVersionCard({
  job,
  version,
  playing,
  choosing,
  onPlay,
  onChoose,
}: HummingVersionCardProps) {
  const chosen = job.chosen_version === version.number
  const ai = version.ai
  const aiPending = Boolean(ai && (ai.status === 'queued' || ai.status === 'processing'))
  const aiFailed = ai?.status === 'failed'
  const locked = (job.chosen_version !== null && !chosen) || job.status !== 'completed' || aiPending

  return (
    <article
      className={cn(
        'flex min-h-[172px] flex-col gap-3 rounded-xl border bg-card-hover p-3 shadow-sm transition-colors sm:p-4',
        chosen
          ? 'border-primary bg-primary-soft shadow-[0_0_0_1px_var(--color-primary)]'
          : 'border-transparent hover:border-border-strong'
      )}
    >
      <div className="flex min-w-0 items-start justify-between gap-3">
        <div className="flex min-w-0 items-center gap-3">
          <div className="flex h-10 w-10 shrink-0 items-center justify-center overflow-hidden rounded-lg bg-primary-soft text-primary">
            {ai?.cover_url ? (
              <img src={ai.cover_url} alt="" className="h-full w-full object-cover" />
            ) : (
              <Music2 size={18} aria-hidden="true" />
            )}
          </div>
          <div className="min-w-0">
            <p className="text-[11px] font-semibold uppercase tracking-wide text-muted">
              Versión {version.number}
            </p>
            <h3 className="truncate font-semibold text-white">{styleLabel(version.style)}</h3>
            <p className="text-xs text-muted">
              {ai?.status === 'completed' ? 'Producida con IA' : 'Melodía generada'}
            </p>
          </div>
        </div>
        {version.number === 1 && <Badge variant="primary">Principal</Badge>}
      </div>

      {ai?.status === 'completed' && ai.similarity && (
        <SimilarityBadge similarity={ai.similarity} />
      )}

      <div className="mt-auto flex flex-wrap items-center gap-2 border-t border-border-strong/60 pt-3">
        <button
          type="button"
          onClick={onPlay}
          disabled={aiPending}
          aria-label={
            playing
              ? `Pausar ${styleLabel(version.style)}`
              : `Escuchar ${styleLabel(version.style)}`
          }
          title={playing ? 'Pausar versión' : 'Escuchar versión'}
          className="inline-flex h-9 flex-1 items-center justify-center gap-1.5 rounded-lg bg-primary px-3 text-black transition-colors hover:bg-primary-hover disabled:cursor-wait disabled:opacity-60 sm:flex-none"
        >
          {aiPending ? (
            <LoaderCircle size={18} className="animate-spin" aria-hidden="true" />
          ) : playing ? (
            <Pause size={18} fill="currentColor" aria-hidden="true" />
          ) : (
            <Play size={18} fill="currentColor" aria-hidden="true" />
          )}
          <span className="text-xs font-semibold">{playing ? 'Pausar' : 'Escuchar'}</span>
        </button>

        {aiPending ? (
          <span className="text-xs text-muted">Mejorando con IA…</span>
        ) : chosen ? (
          <span className="inline-flex items-center gap-1.5 text-sm font-medium text-success">
            <Check size={16} aria-hidden="true" /> Elegida · En tu biblioteca
          </span>
        ) : (
          <Button
            variant="secondary"
            size="sm"
            onClick={onChoose}
            loading={choosing}
            disabled={locked}
            title={
              job.status !== 'completed'
                ? 'Podrás elegir cuando terminen todas las versiones'
                : undefined
            }
            leftIcon={<Check size={14} aria-hidden="true" />}
          >
            Elegir
          </Button>
        )}

        {version.midi_url && (
          <a
            href={version.midi_url}
            download
            target="_blank"
            rel="noopener noreferrer"
            className="ml-auto inline-flex items-center gap-1 text-xs text-muted transition-colors hover:text-white"
            title="Descargar MIDI"
          >
            <Download size={14} aria-hidden="true" /> MIDI
          </a>
        )}
      </div>

      {aiFailed && (
        <p className="text-xs text-muted">
          No se pudo producir con IA; se usa la versión original.
        </p>
      )}
    </article>
  )
}
