import { ListMusic, Plus } from 'lucide-react'

import { Button } from '../../../components/ui'

interface PlaylistsPageHeaderProps {
  subtitle: string
  showCreate: boolean
  onCreate: () => void
}

export default function PlaylistsPageHeader({
  subtitle,
  showCreate,
  onCreate,
}: PlaylistsPageHeaderProps) {
  return (
    <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <ListMusic size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">
            Organización musical
          </span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">Playlists</h1>
        <p className="mt-1 max-w-2xl text-sm text-muted">{subtitle}</p>
      </div>

      {showCreate && (
        <Button variant="primary" leftIcon={<Plus size={15} />} onClick={onCreate}>
          Nueva playlist
        </Button>
      )}
    </header>
  )
}
