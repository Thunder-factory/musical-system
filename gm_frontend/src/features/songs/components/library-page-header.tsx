import { Library, Plus } from 'lucide-react'

import { Button } from '../../../components/ui'

interface LibraryPageHeaderProps {
  onCreate: () => void
}

export default function LibraryPageHeader({ onCreate }: LibraryPageHeaderProps) {
  return (
    <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <Library size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">
            Tu colección musical
          </span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
          Tu biblioteca
        </h1>
        <p className="mt-1 max-w-2xl text-sm text-muted">
          Tus canciones generadas, listas para escuchar.
        </p>
      </div>

      <Button leftIcon={<Plus size={16} aria-hidden="true" />} onClick={onCreate}>
        Crear canción
      </Button>
    </header>
  )
}
