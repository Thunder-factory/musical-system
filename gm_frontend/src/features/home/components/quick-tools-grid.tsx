import {
  AudioLines,
  AudioWaveform,
  BookOpen,
  Languages,
  Music2,
  ScanFace,
  SlidersHorizontal,
} from 'lucide-react'
import QuickToolCard from './quick-tool-card'

const QUICK_TOOLS = [
  {
    to: '/create',
    icon: Music2,
    title: 'Crear canción',
    desc: 'Música y letra desde tu idea',
    featured: true,
  },
  {
    to: '/library',
    icon: BookOpen,
    title: 'Biblioteca',
    desc: 'Vuelve a tus canciones',
  },
  {
    to: '/humming',
    icon: AudioLines,
    title: 'Tararear',
    desc: 'Convierte tu voz en temas',
  },
  {
    to: '/faceswap',
    icon: ScanFace,
    title: 'Cambiar caras',
    desc: 'Tu rostro en un videoclip',
  },
  {
    to: '/stems',
    icon: AudioWaveform,
    title: 'Separar pistas',
    desc: 'Extrae voz e instrumental',
  },
  {
    to: '/traducciones',
    icon: Languages,
    title: 'Traducciones',
    desc: 'Dobla videos a otro idioma',
  },
  {
    to: '/mix',
    icon: SlidersHorizontal,
    title: 'Mix DJ',
    desc: 'Mezcla y edita tus pistas',
  },
]

export function QuickToolsGrid() {
  return (
    <section aria-label="Accesos rápidos">
      <div className="mb-3 flex items-center justify-between">
        <h2 className="text-xs font-semibold uppercase tracking-[0.14em] text-muted">
          Herramientas principales
        </h2>
      </div>
      <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
        {QUICK_TOOLS.map((tool) => {
          return (
            <QuickToolCard
              key={tool.to}
              to={tool.to}
              icon={tool.icon}
              title={tool.title}
              description={tool.desc}
              featured={tool.featured}
            />
          )
        })}
      </div>
    </section>
  )
}

export default QuickToolsGrid
