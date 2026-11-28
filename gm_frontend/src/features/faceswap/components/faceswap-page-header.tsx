import { ScanFace } from 'lucide-react'

export default function FaceSwapPageHeader() {
  return (
    <header>
      <div className="flex items-center gap-2 text-primary">
        <ScanFace size={18} aria-hidden="true" />
        <span className="text-xs font-semibold uppercase tracking-[0.16em]">Cambiar caras</span>
      </div>
      <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
        Crea un video con tu cara
      </h1>
      <p className="mt-1 max-w-2xl text-sm text-muted">
        Sube una foto y un video para crear una nueva versión con tu rostro.
      </p>
    </header>
  )
}
