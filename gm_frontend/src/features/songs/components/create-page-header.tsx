import { Music2 } from 'lucide-react'

export default function CreatePageHeader() {
  return (
    <header>
      <div className="flex items-center gap-2 text-primary">
        <Music2 size={18} aria-hidden="true" />
        <span className="text-xs font-semibold uppercase tracking-[0.16em]">
          Creador de canciones
        </span>
      </div>
      <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
        Crear canción
      </h1>
      <p className="mt-1 text-sm text-muted">Describe tu idea y conviértela en canción.</p>
    </header>
  )
}
