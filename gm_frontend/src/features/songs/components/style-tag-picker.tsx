import { useCallback, useEffect, useRef, useState } from 'react'
import { Check, X } from 'lucide-react'

import { useDismissableLayer } from '../../../hooks/useDismissableLayer'
import { cn } from '../../../lib/cn'

export type SelectedTagsMap = Record<'genres' | 'moods' | 'tempo', string[]>

interface TagGroupConfig {
  id: keyof SelectedTagsMap
  label: string
  options: string[]
}

const TAG_GROUPS: TagGroupConfig[] = [
  {
    id: 'genres',
    label: 'Género',
    options: ['Pop', 'Rock', 'Lofi', 'Jazz', 'Reggaetón', 'Salsa', 'Electrónica', 'Acústico'],
  },
  {
    id: 'moods',
    label: 'Ambiente',
    options: ['Chill', 'Melancólico', 'Feliz', 'Energético', 'Romántico', 'Oscuro'],
  },
  {
    id: 'tempo',
    label: 'Ritmo',
    options: ['Lento', 'Medio', 'Rápido'],
  },
]

interface StyleTagPickerProps {
  selected: SelectedTagsMap
  disabled?: boolean
  onChange: (group: keyof SelectedTagsMap, values: string[]) => void
}

interface MultiTagSelectProps {
  label: string
  options: string[]
  values: string[]
  disabled: boolean
  onChange: (values: string[]) => void
}

function MultiTagSelect({ label, options, values, disabled, onChange }: MultiTagSelectProps) {
  const containerRef = useRef<HTMLDivElement>(null)
  const [open, setOpen] = useState(false)
  const [openUpward, setOpenUpward] = useState(false)
  const close = useCallback(() => setOpen(false), [])
  useDismissableLayer(containerRef, open, close)

  const updatePlacement = useCallback(() => {
    const rect = containerRef.current?.getBoundingClientRect()
    if (!rect) {
      return
    }
    const menuHeight = 220
    const spaceBelow = window.innerHeight - rect.bottom
    const spaceAbove = rect.top
    setOpenUpward(spaceBelow < menuHeight && spaceAbove > spaceBelow)
  }, [])

  useEffect(() => {
    if (!open) {
      return
    }
    updatePlacement()
    window.addEventListener('resize', updatePlacement)
    window.addEventListener('scroll', updatePlacement, true)
    return () => {
      window.removeEventListener('resize', updatePlacement)
      window.removeEventListener('scroll', updatePlacement, true)
    }
  }, [open, updatePlacement])

  function toggleOption(option: string) {
    const next = values.includes(option)
      ? values.filter((value) => value !== option)
      : [...values, option]
    onChange(next)
  }

  function removeValue(value: string) {
    onChange(values.filter((item) => item !== value))
  }

  return (
    <div className="flex flex-col gap-1.5">
      <span className="text-xs font-semibold text-muted">{label}</span>
      <div ref={containerRef} className="relative">
        <div className="flex min-h-10 flex-wrap items-center gap-1.5 rounded-lg border border-border-strong bg-card px-2.5 py-1.5 transition-colors focus-within:border-primary">
          {values.map((value) => (
            <span
              key={value}
              className="inline-flex items-center gap-1 rounded-md border border-primary/40 bg-primary-soft px-2 py-1 text-xs font-medium text-primary"
            >
              {value}
              <button
                type="button"
                disabled={disabled}
                aria-label={`Quitar ${value} de ${label}`}
                onClick={() => removeValue(value)}
                className="rounded-sm text-primary transition-colors hover:text-white focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-primary disabled:cursor-not-allowed disabled:opacity-50"
              >
                <X size={13} aria-hidden="true" />
              </button>
            </span>
          ))}
          <button
            type="button"
            disabled={disabled}
            aria-haspopup="listbox"
            aria-expanded={open}
            aria-label={`Seleccionar ${label.toLowerCase()}`}
            onClick={() => {
              if (!open) {
                updatePlacement()
              }
              setOpen((current) => !current)
            }}
            className={cn(
              'min-w-24 flex-1 py-1 text-left text-xs transition-colors focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-primary',
              values.length ? 'text-muted' : 'text-[var(--text-placeholder)]',
              disabled && 'cursor-not-allowed opacity-50'
            )}
          >
            {values.length ? 'Agregar otra opción' : `Seleccionar ${label.toLowerCase()}`}
          </button>
        </div>

        {open && (
          <ul
            role="listbox"
            aria-label={label}
            aria-multiselectable="true"
            className={cn(
              'absolute left-0 right-0 z-40 max-h-52 overflow-y-auto rounded-xl border border-border-strong bg-surface p-1 shadow-[var(--shadow)]',
              openUpward ? 'bottom-[calc(100%+4px)]' : 'top-[calc(100%+4px)]'
            )}
          >
            {options.map((option) => {
              const active = values.includes(option)
              return (
                <li key={option} role="option" aria-selected={active}>
                  <button
                    type="button"
                    onClick={() => toggleOption(option)}
                    className={cn(
                      'flex w-full items-center justify-between gap-2 rounded-lg px-3 py-2 text-left text-sm transition-colors hover:bg-card-hover',
                      active ? 'font-semibold text-primary' : 'text-white'
                    )}
                  >
                    <span>{option}</span>
                    {active && <Check size={14} aria-hidden="true" />}
                  </button>
                </li>
              )
            })}
          </ul>
        )}
      </div>
    </div>
  )
}

export function StyleTagPicker({ selected, disabled = false, onChange }: StyleTagPickerProps) {
  return (
    <div className="flex flex-col gap-3 rounded-xl border border-border bg-surface p-3.5">
      {TAG_GROUPS.map((group) => (
        <MultiTagSelect
          key={group.id}
          label={group.label}
          options={group.options}
          values={selected[group.id]}
          disabled={disabled}
          onChange={(values) => onChange(group.id, values)}
        />
      ))}
    </div>
  )
}

export default StyleTagPicker
