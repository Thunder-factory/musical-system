import type { ReactNode } from 'react'
import { Link } from 'react-router-dom'

interface SectionHeaderProps {
  icon: ReactNode
  title: string
  subtitle: string
  actionTo: string
}

export default function SectionHeader({ icon, title, subtitle, actionTo }: SectionHeaderProps) {
  return (
    <div className="mb-4 flex items-end justify-between gap-3">
      <div className="flex items-center gap-2.5">
        <div className="text-primary">{icon}</div>
        <div>
          <h2 className="text-lg font-bold text-white">{title}</h2>
          <p className="text-xs text-muted">{subtitle}</p>
        </div>
      </div>
      <Link to={actionTo} className="shrink-0 text-xs font-semibold text-primary hover:underline">
        Ver todo
      </Link>
    </div>
  )
}
