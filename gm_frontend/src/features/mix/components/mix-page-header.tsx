import { Plus, SlidersHorizontal } from 'lucide-react'

import { Button } from '../../../components/ui'

interface MixPageHeaderProps {
  onCreate: () => void
}

export default function MixPageHeader({ onCreate }: MixPageHeaderProps) {
  return (
    <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <SlidersHorizontal size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">
            Estudio de mezcla
          </span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">Mix DJ</h1>
        <p className="mt-1 max-w-2xl text-sm text-muted">
          Organiza y mezcla pistas en una línea de tiempo.
        </p>
      </div>

      <Button variant="primary" leftIcon={<Plus size={15} />} onClick={onCreate}>
        Nuevo proyecto
      </Button>
    </header>
  )
}
