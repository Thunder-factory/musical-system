import { useState } from 'react'
import { Settings2 } from 'lucide-react'

import { Button, Modal } from '../../../components/ui'
import { DURATION_OPTIONS, LANGUAGE_OPTIONS, VOCAL_OPTIONS } from '../lib/create-song-options'
import CreateOptionsPanel, { type CreateOptionsPanelProps } from './create-options-panel'

export type CreateSettingsModalProps = CreateOptionsPanelProps

export default function CreateSettingsModal({
  duration,
  vocalType,
  language,
  guidanceScale,
  inferStep,
  disabled = false,
  onDurationChange,
  onVocalTypeChange,
  onLanguageChange,
  onGuidanceScaleChange,
  onInferStepChange,
}: CreateSettingsModalProps) {
  const [open, setOpen] = useState(false)
  const durationLabel =
    DURATION_OPTIONS.find((option) => Number(option.value) === duration)?.label ?? `${duration} s`
  const vocalLabel =
    VOCAL_OPTIONS.find((option) => option.value === vocalType)?.label ?? 'Automática'
  const languageLabel =
    LANGUAGE_OPTIONS.find((option) => option.value === language)?.label ?? 'Español'

  return (
    <>
      <Button
        type="button"
        variant="ghost"
        size="sm"
        disabled={disabled}
        leftIcon={<Settings2 size={16} aria-hidden="true" />}
        onClick={() => setOpen(true)}
        aria-label="Abrir ajustes de generación"
      >
        Ajustes
      </Button>

      <Modal
        open={open}
        onClose={() => setOpen(false)}
        title="Ajustes de generación"
        size="lg"
        preventClose={disabled}
        footer={
          <Button
            type="button"
            variant="secondary"
            onClick={() => setOpen(false)}
            disabled={disabled}
          >
            Listo
          </Button>
        }
      >
        <div className="mb-5 rounded-xl border border-border bg-surface px-3.5 py-3 text-xs text-muted">
          <span className="font-semibold text-white">Actual:</span> {durationLabel} · {vocalLabel} ·{' '}
          {languageLabel}
        </div>
        <CreateOptionsPanel
          duration={duration}
          vocalType={vocalType}
          language={language}
          guidanceScale={guidanceScale}
          inferStep={inferStep}
          disabled={disabled}
          onDurationChange={onDurationChange}
          onVocalTypeChange={onVocalTypeChange}
          onLanguageChange={onLanguageChange}
          onGuidanceScaleChange={onGuidanceScaleChange}
          onInferStepChange={onInferStepChange}
        />
      </Modal>
    </>
  )
}
