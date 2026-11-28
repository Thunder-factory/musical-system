import { Plus, UsersRound } from 'lucide-react'
import { useNavigate } from 'react-router-dom'

import { Button } from '../../../components/ui'

export default function CommunityPageHeader() {
  const navigate = useNavigate()

  return (
    <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <UsersRound size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">
            Comunidad musical
          </span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">Comunidad</h1>
        <p className="mt-1 max-w-2xl text-sm text-muted">
          Explora y escucha creaciones de otros usuarios.
        </p>
      </div>
      <Button variant="primary" leftIcon={<Plus size={15} />} onClick={() => navigate('/library')}>
        Publicar canción
      </Button>
    </header>
  )
}
