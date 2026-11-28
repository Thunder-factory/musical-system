import { FileVideo, Languages } from 'lucide-react'

import { Badge, EmptyState, type BadgeVariant } from '../../../components/ui'
import { cn } from '../../../lib/cn'
import type { TranslationJob } from '../api/translations.api'
import { LANGUAGE_NAMES, TRANSLATION_STATUS_LABELS } from '../lib/translation-constants'

const STATUS_VARIANTS: Record<string, BadgeVariant> = {
  queued: 'warning',
  processing: 'warning',
  completed: 'success',
  failed: 'error',
}

interface TranslationHistoryProps {
  history: TranslationJob[]
  activeJobId: string | null
  onSelect: (id: string) => void
}

export default function TranslationHistory({
  history,
  activeJobId,
  onSelect,
}: TranslationHistoryProps) {
  return (
    <section className="flex min-w-0 flex-col gap-3" aria-label="Historial de traducciones">
      <h2 className="text-sm font-semibold text-white">Historial de traducciones</h2>

      {history.length === 0 ? (
        <EmptyState
          icon={<Languages size={20} aria-hidden="true" />}
          title="Sin traducciones todavía"
          description="Sube un video musical arriba para doblarlo a otro idioma."
          className="py-6"
        />
      ) : (
        <div className="scrollbar-hidden flex max-h-[min(60vh,30rem)] flex-col gap-2 overflow-y-auto overscroll-contain pr-1">
          {history.map((item) => {
            const selected = item.id === activeJobId
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelect(item.id)}
                className={cn(
                  'flex w-full items-center gap-3 rounded-xl border bg-card-hover px-3 py-2 text-left transition-colors',
                  selected
                    ? 'border-primary bg-primary-soft shadow-[inset_0_0_0_1px_var(--color-primary)]'
                    : 'border-transparent hover:border-border-strong'
                )}
                aria-pressed={selected}
              >
                <span className="flex h-10 w-8 shrink-0 items-center justify-center rounded-md bg-card">
                  <FileVideo size={16} className="text-primary" aria-hidden="true" />
                </span>
                <div className="min-w-0">
                  <p className="truncate text-sm font-medium text-white">
                    {item.song_title || item.source_filename}
                  </p>
                  <p className="text-xs text-muted">
                    {LANGUAGE_NAMES[item.target_language] ?? item.target_language} ·{' '}
                    {new Date(item.created_at).toLocaleDateString('es-ES', {
                      day: 'numeric',
                      month: 'short',
                      year: 'numeric',
                    })}
                  </p>
                </div>
                <Badge
                  className="ml-auto shrink-0"
                  variant={STATUS_VARIANTS[item.status] ?? 'neutral'}
                >
                  {TRANSLATION_STATUS_LABELS[item.status] ?? item.status}
                  {['queued', 'processing'].includes(item.status) ? ` · ${item.progress_pct}%` : ''}
                </Badge>
              </button>
            )
          })}
        </div>
      )}
    </section>
  )
}
