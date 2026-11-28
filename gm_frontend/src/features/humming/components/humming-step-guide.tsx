import { createElement } from 'react'
import { AudioLines, CheckCircle2, Sparkles } from 'lucide-react'

const STEPS = [
  { number: '1', icon: AudioLines, label: 'Graba o sube tu audio' },
  { number: '2', icon: Sparkles, label: 'Analizamos tu melodía' },
  { number: '3', icon: CheckCircle2, label: 'Escucha y elige una versión' },
]

export default function HummingStepGuide() {
  return (
    <section aria-label="Cómo funciona Tararear">
      <ol className="grid grid-cols-1 gap-2.5 sm:grid-cols-3">
        {STEPS.map(({ number, icon, label }) => (
          <li
            key={number}
            className="flex items-center gap-2.5 rounded-xl border border-border bg-card px-3.5 py-3"
          >
            <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full bg-primary-soft text-primary">
              {createElement(icon, { size: 15, 'aria-hidden': true })}
            </span>
            <div className="flex min-w-0 items-center gap-2">
              <span className="text-xs font-bold text-primary">{number}</span>
              <span className="truncate text-xs font-medium text-white">{label}</span>
            </div>
          </li>
        ))}
      </ol>
    </section>
  )
}
