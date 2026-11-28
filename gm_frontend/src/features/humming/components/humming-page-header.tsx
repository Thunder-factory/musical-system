import { AudioLines } from 'lucide-react'

export default function HummingPageHeader() {
  return (
    <header>
      <div className="flex items-center gap-2 text-primary">
        <AudioLines size={18} aria-hidden="true" />
        <span className="text-xs font-semibold uppercase tracking-[0.16em]">
          Creador de melodías
        </span>
      </div>
      <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
        Convierte un tarareo en una melodía
      </h1>
      <p className="mt-1 max-w-2xl text-sm text-muted">
        Graba o sube un audio corto y la IA detectará su melodía, ritmo y tonalidad para crear
        nuevas versiones.
      </p>
    </header>
  )
}
