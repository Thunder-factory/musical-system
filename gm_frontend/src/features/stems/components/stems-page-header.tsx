import { AudioWaveform } from 'lucide-react'

export default function StemsPageHeader() {
  return (
    <header>
      <div className="flex items-center gap-2 text-primary">
        <AudioWaveform size={18} aria-hidden="true" />
        <span className="text-xs font-semibold uppercase tracking-[0.16em]">
          Separación de audio
        </span>
      </div>
      <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
        Separar pistas
      </h1>
      <p className="mt-1 max-w-2xl text-sm text-muted">
        Extrae la voz y el instrumental de una canción para reproducirlos o descargarlos por
        separado.
      </p>
    </header>
  )
}
