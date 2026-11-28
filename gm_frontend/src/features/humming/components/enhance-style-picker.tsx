import { Input, Select, type SelectGroup } from '../../../components/ui'
import { cn } from '../../../lib/cn'
import type { HummingFidelity, HummingStyle } from '../api/humming.api'
import { CUSTOM_HUMMING_STYLE, FIDELITY_LABELS } from '../lib/humming-constants'

interface EnhanceStylePickerProps {
  groups: [string, HummingStyle[]][]
  fidelities: HummingFidelity[]
  style: string
  customStyle: string
  fidelity: HummingFidelity
  onStyleChange: (value: string) => void
  onCustomStyleChange: (value: string) => void
  onFidelityChange: (value: HummingFidelity) => void
}

export default function EnhanceStylePicker({
  groups,
  fidelities,
  style,
  customStyle,
  fidelity,
  onStyleChange,
  onCustomStyleChange,
  onFidelityChange,
}: EnhanceStylePickerProps) {
  const styleGroups: SelectGroup[] = [
    ...groups.map(([group, styles]) => ({
      label: group,
      options: styles.map((item) => ({
        value: item.key,
        label: item.experimental ? `${item.label} · experimental` : item.label,
      })),
    })),
    { label: 'Otro', options: [{ value: CUSTOM_HUMMING_STYLE, label: 'Describir mi estilo' }] },
  ]

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-col gap-1.5">
        <Select
          label="Estilo"
          value={style}
          onChange={onStyleChange}
          groups={styleGroups}
          placeholder="Elige un estilo"
          disabled={styleGroups.every((group) => group.options.length === 0)}
        />
        {style === CUSTOM_HUMMING_STYLE && (
          <Input
            aria-label="Describe el estilo"
            value={customStyle}
            onChange={(event) => onCustomStyleChange(event.target.value)}
            maxLength={200}
            placeholder="Ej.: cumbia con sintetizadores y charango"
          />
        )}
      </div>

      <fieldset className="flex flex-col gap-2">
        <legend className="mb-2 text-sm font-medium text-white">Fidelidad a tu melodía</legend>
        <div
          className="grid grid-cols-3 gap-2"
          role="radiogroup"
          aria-label="Fidelidad a tu melodía"
        >
          {fidelities.map((key) => (
            <label
              key={key}
              className="flex cursor-pointer items-center gap-2 py-1 text-xs text-white transition-colors hover:text-primary"
            >
              <input
                type="radio"
                name="humming-fidelity"
                value={key}
                checked={fidelity === key}
                onChange={() => onFidelityChange(key)}
                className="sr-only"
              />
              <span
                className={cn(
                  'flex h-4 w-4 shrink-0 items-center justify-center rounded-full border',
                  fidelity === key
                    ? 'border-primary bg-primary-soft'
                    : 'border-border-strong bg-card-hover'
                )}
                aria-hidden="true"
              >
                {fidelity === key && <span className="h-2 w-2 rounded-full bg-primary" />}
              </span>
              <span className={cn('block', fidelity === key && 'font-semibold text-primary')}>
                {FIDELITY_LABELS[key]?.label ?? key}
              </span>
            </label>
          ))}
        </div>
        <p className="text-xs text-muted">{FIDELITY_LABELS[fidelity]?.hint}</p>
      </fieldset>
    </div>
  )
}
