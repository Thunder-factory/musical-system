import { createElement } from 'react'
import type { LucideIcon } from 'lucide-react'
import { Link } from 'react-router-dom'

import { cn } from '../../../lib/cn'

interface QuickToolCardProps {
  to: string
  icon: LucideIcon
  title: string
  description: string
  featured?: boolean
}

export default function QuickToolCard({
  to,
  icon,
  title,
  description,
  featured = false,
}: QuickToolCardProps) {
  return (
    <Link
      to={to}
      className={cn(
        'group flex items-center gap-3 rounded-xl border transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary',
        featured
          ? 'col-span-2 border-primary/50 bg-primary-soft px-4 py-4 hover:border-primary sm:col-span-2 lg:col-span-2'
          : 'border-border bg-card px-3.5 py-3 hover:border-border-strong'
      )}
    >
      <span
        className={cn(
          'flex shrink-0 items-center justify-center rounded-lg transition-colors',
          featured
            ? 'h-11 w-11 bg-primary text-black group-hover:bg-primary-hover'
            : 'h-9 w-9 bg-card-hover text-muted group-hover:text-primary'
        )}
      >
        {createElement(icon, { size: featured ? 20 : 17, 'aria-hidden': true })}
      </span>
      <div className="min-w-0">
        <p
          className={cn(
            'truncate text-white',
            featured ? 'text-sm font-bold' : 'text-sm font-semibold'
          )}
        >
          {title}
        </p>
        <p className="truncate text-xs text-muted">{description}</p>
      </div>
    </Link>
  )
}
