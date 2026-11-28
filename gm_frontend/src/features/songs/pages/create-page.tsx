import { useCallback, useState, type FormEvent } from 'react'

import { useAuthStore } from '../../../store/auth.store'
import CreateMainForm from '../components/create-main-form'
import CreatePreviewCard from '../components/create-preview-card'
import CreatePageHeader from '../components/create-page-header'
import type { SelectedTagsMap } from '../components/style-tag-picker'
import { useCreateSongJob } from '../hooks/useCreateSongJob'
import { buildCreateSongPayload, validateCreateForm } from '../lib/create-song-form'
import type { CreateMode, SongLanguage, VocalType } from '../lib/create-song-options'

const INITIAL_TAGS: SelectedTagsMap = { genres: [], moods: [], tempo: [] }

export default function CreatePage() {
  const user = useAuthStore((s) => s.user)

  const [mode, setMode] = useState<CreateMode>('description')
  const [duration, setDuration] = useState(40)
  const [vocalType, setVocalType] = useState<VocalType>('auto')
  const [language, setLanguage] = useState<SongLanguage>('es')
  const [guidanceScale, setGuidanceScale] = useState(10)
  const [inferStep, setInferStep] = useState(100)

  const [title, setTitle] = useState('')
  const [description, setDescription] = useState('')
  const [prompt, setPrompt] = useState('')
  const [lyrics, setLyrics] = useState('')
  const [describedLyrics, setDescribedLyrics] = useState('')
  const [selectedTags, setSelectedTags] = useState<SelectedTagsMap>(INITIAL_TAGS)

  const handleRecoverTitle = useCallback((recovered: string) => setTitle(recovered), [])
  const { stage, ready, errorMsg, setErrorMsg, submitGeneration, resetJob } = useCreateSongJob(
    title,
    handleRecoverTitle
  )

  const selectedTagValues = Object.values(selectedTags).flat()
  const isBusy = stage === 'submitting' || stage === 'polling'

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    const values = {
      mode,
      title,
      description,
      prompt,
      lyrics,
      describedLyrics,
      selectedTagValues,
      duration,
      vocalType,
      language,
      guidanceScale,
      inferStep,
    }
    const validationError = validateCreateForm(values)
    if (validationError) {
      setErrorMsg(validationError)
      return
    }
    void submitGeneration(buildCreateSongPayload(values))
  }

  function handleReset() {
    resetJob()
    setTitle('')
    setDescription('')
    setPrompt('')
    setLyrics('')
    setDescribedLyrics('')
    setSelectedTags(INITIAL_TAGS)
    setDuration(40)
    setVocalType('auto')
    setLanguage('es')
    setGuidanceScale(10)
    setInferStep(100)
  }

  return (
    <div className="min-h-full px-4 pb-20 pt-6 sm:px-8">
      <div className="mx-auto flex w-full max-w-[1100px] flex-col gap-6">
        <CreatePageHeader />

        <div className="grid grid-cols-1 items-start gap-5 lg:grid-cols-[minmax(0,1.45fr)_minmax(300px,0.75fr)]">
          <CreateMainForm
            mode={mode}
            title={title}
            description={description}
            prompt={prompt}
            lyrics={lyrics}
            describedLyrics={describedLyrics}
            selectedTags={selectedTags}
            disabled={isBusy}
            errorMessage={errorMsg && stage === 'idle' ? errorMsg : null}
            duration={duration}
            vocalType={vocalType}
            language={language}
            guidanceScale={guidanceScale}
            inferStep={inferStep}
            onSubmit={handleSubmit}
            onModeChange={(nextMode) => {
              setMode(nextMode)
              setErrorMsg(null)
            }}
            onTitleChange={setTitle}
            onDescriptionChange={setDescription}
            onPromptChange={setPrompt}
            onLyricsChange={setLyrics}
            onDescribedLyricsChange={setDescribedLyrics}
            onTagsChange={(group, values) =>
              setSelectedTags((current) => ({ ...current, [group]: values }))
            }
            onDurationChange={setDuration}
            onVocalTypeChange={setVocalType}
            onLanguageChange={setLanguage}
            onGuidanceScaleChange={setGuidanceScale}
            onInferStepChange={setInferStep}
          />

          <CreatePreviewCard
            title={title}
            credits={user?.credit_balance ?? 0}
            mode={mode}
            duration={duration}
            vocalType={vocalType}
            language={language}
            selectedTagCount={selectedTagValues.length}
            stage={stage}
            ready={ready}
            errorMsg={errorMsg}
            onReset={handleReset}
          />
        </div>
      </div>
    </div>
  )
}
