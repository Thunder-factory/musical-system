import type { FormEventHandler } from 'react'

import { FormField, Input } from '../../../components/ui'
import type { CreateMode } from '../lib/create-song-options'
import CreateContentFields from './create-content-fields'
import CreateModeTabs from './create-mode-tabs'
import CreateSettingsModal, { type CreateSettingsModalProps } from './create-settings-modal'
import StyleTagPicker, { type SelectedTagsMap } from './style-tag-picker'

interface CreateMainFormProps extends CreateSettingsModalProps {
  mode: CreateMode
  title: string
  description: string
  prompt: string
  lyrics: string
  describedLyrics: string
  selectedTags: SelectedTagsMap
  disabled: boolean
  errorMessage: string | null
  onSubmit: FormEventHandler<HTMLFormElement>
  onModeChange: (mode: CreateMode) => void
  onTitleChange: (value: string) => void
  onDescriptionChange: (value: string) => void
  onPromptChange: (value: string) => void
  onLyricsChange: (value: string) => void
  onDescribedLyricsChange: (value: string) => void
  onTagsChange: (group: keyof SelectedTagsMap, values: string[]) => void
}

export default function CreateMainForm({
  mode,
  title,
  description,
  prompt,
  lyrics,
  describedLyrics,
  selectedTags,
  disabled,
  errorMessage,
  onSubmit,
  onModeChange,
  onTitleChange,
  onDescriptionChange,
  onPromptChange,
  onLyricsChange,
  onDescribedLyricsChange,
  onTagsChange,
  duration,
  vocalType,
  language,
  guidanceScale,
  inferStep,
  onDurationChange,
  onVocalTypeChange,
  onLanguageChange,
  onGuidanceScaleChange,
  onInferStepChange,
}: CreateMainFormProps) {
  return (
    <form
      id="create-song-form"
      onSubmit={onSubmit}
      noValidate
      className="flex flex-col gap-5 rounded-2xl border border-border bg-card p-5"
    >
      <div className="flex items-start justify-between gap-4 border-b border-border pb-4">
        <div>
          <h2 className="text-base font-bold text-white">Detalles de tu canción</h2>
          <p className="mt-1 text-xs text-muted">Define la idea y el estilo de tu creación.</p>
        </div>
        <CreateSettingsModal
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
      </div>

      <FormField label="Título" required>
        <Input
          value={title}
          onChange={(event) => onTitleChange(event.target.value)}
          placeholder="Ej. Ecos de medianoche"
          disabled={disabled}
          maxLength={200}
        />
      </FormField>

      <CreateModeTabs mode={mode} disabled={disabled} onChange={onModeChange} />

      <CreateContentFields
        mode={mode}
        description={description}
        prompt={prompt}
        lyrics={lyrics}
        describedLyrics={describedLyrics}
        disabled={disabled}
        onDescriptionChange={onDescriptionChange}
        onPromptChange={onPromptChange}
        onLyricsChange={onLyricsChange}
        onDescribedLyricsChange={onDescribedLyricsChange}
      />

      <div className="flex flex-col gap-2">
        <span className="text-xs font-semibold text-muted">Etiquetas de estilo</span>
        <StyleTagPicker selected={selectedTags} disabled={disabled} onChange={onTagsChange} />
      </div>

      {errorMessage && (
        <p role="alert" className="text-sm text-error">
          {errorMessage}
        </p>
      )}
    </form>
  )
}
