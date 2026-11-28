import { AudioLines } from 'lucide-react'

import { EmptyState } from '../../../components/ui'
import type { HummingJob } from '../api/humming.api'
import HummingHistoryItem from './humming-history-item'

interface HummingHistoryProps {
  jobs: HummingJob[]
  activeJobId: string | null
  onSelect: (id: string) => void
}

export default function HummingHistory({ jobs, activeJobId, onSelect }: HummingHistoryProps) {
  return (
    <section className="flex min-w-0 flex-col gap-3" aria-labelledby="humming-history-title">
      <h2 id="humming-history-title" className="text-sm font-semibold text-white">
        Mis tarareos
      </h2>

      {jobs.length === 0 ? (
        <EmptyState
          icon={<AudioLines size={20} aria-hidden="true" />}
          title="Sin tarareos todavía"
          description="Graba una melodía arriba para generar versiones musicales."
          className="py-6"
        />
      ) : (
        <ul className="scrollbar-hidden flex max-h-[min(60vh,34rem)] flex-col gap-2 overflow-y-auto overscroll-contain pr-1">
          {jobs.map((item) => (
            <HummingHistoryItem
              key={item.id}
              job={item}
              active={item.id === activeJobId}
              onSelect={onSelect}
            />
          ))}
        </ul>
      )}
    </section>
  )
}
