import { Link } from 'react-router-dom'
import { BookOpen, Coins, Plus } from 'lucide-react'

import { Button } from '../../../components/ui'
import type { AuthUser } from '../../../store/auth.store'

interface InicioHeaderProps {
  user: AuthUser | null
  onCreate: () => void
}

function getFirstName(user: AuthUser | null) {
  const name = user?.full_name?.trim()
  return name ? name.split(/\s+/)[0] : 'de nuevo'
}

export default function InicioHeader({ user, onCreate }: InicioHeaderProps) {
  return (
    <header className="flex flex-col gap-5 border-b border-border pb-6 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <p className="text-xs font-semibold uppercase tracking-[0.16em] text-primary">
          Tu estudio musical
        </p>
        <h1 className="mt-1 text-2xl font-bold tracking-tight sm:text-3xl">
          Hola, {getFirstName(user)}
        </h1>
        <p className="mt-1 text-sm text-muted">Crea, escucha y organiza tu música.</p>
      </div>

      <div className="flex flex-wrap items-center gap-2.5">
        <div className="flex h-10 items-center gap-2 rounded-lg border border-border bg-card px-3.5 text-sm">
          <Coins size={16} className="text-primary" aria-hidden="true" />
          <span className="font-semibold tabular-nums text-white">{user?.credit_balance ?? 0}</span>
          <span className="text-muted">créditos</span>
        </div>
        <Link
          to="/library"
          className="inline-flex h-10 items-center justify-center gap-2 whitespace-nowrap rounded-lg border border-border-strong bg-card-hover px-4 text-sm font-medium text-white transition-colors hover:bg-border-strong focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary"
        >
          <BookOpen size={16} aria-hidden="true" />
          Biblioteca
        </Link>
        <Button leftIcon={<Plus size={16} aria-hidden="true" />} onClick={onCreate}>
          Crear canción
        </Button>
      </div>
    </header>
  )
}
