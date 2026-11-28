import { useEffect, useRef, useState, type ChangeEvent } from 'react'
import { useAudioRecorder } from '../hooks/useAudioRecorder'
import { useHummingUploadDuration } from '../hooks/useHummingUploadDuration'
import { MAX_HUMMING_SECONDS, MIN_HUMMING_SECONDS } from '../lib/humming-constants'
import { HummingRecorderMeter } from './humming-recorder-meter'
import InspirationPanel from './inspiration-panel'
import HummingPreview from './humming-preview'
import HummingSourceSelector, { type HummingSourceMode } from './humming-source-selector'
import HummingSubmitSummary from './humming-submit-summary'
import HummingUploadPanel from './humming-upload-panel'

interface HummingRecorderCardProps {
  busy: boolean
  submitError: string | null
  noCredits: boolean
  onSubmit: (file: File, title: string) => Promise<boolean>
}

export default function HummingRecorderCard({
  busy,
  submitError,
  noCredits,
  onSubmit,
}: HummingRecorderCardProps) {
  const recorder = useAudioRecorder(MAX_HUMMING_SECONDS)
  const [uploaded, setUploaded] = useState<File | null>(null)
  const [uploadedUrl, setUploadedUrl] = useState<string | null>(null)
  const [sourceMode, setSourceMode] = useState<HummingSourceMode>('record')
  const [title, setTitle] = useState('')
  const [sending, setSending] = useState(false)
  const fileInputRef = useRef<HTMLInputElement>(null)

  useEffect(
    () => () => {
      if (uploadedUrl) {
        URL.revokeObjectURL(uploadedUrl)
      }
    },
    [uploadedUrl]
  )

  const isRecording = recorder.state === 'recording'
  const source = sourceMode === 'upload' ? uploaded : (recorder.recording?.file ?? null)
  const previewUrl = sourceMode === 'upload' ? uploadedUrl : (recorder.recording?.url ?? null)
  const uploadedMetadata = useHummingUploadDuration(uploadedUrl)
  const uploadedDuration = uploadedMetadata.duration
  const uploadedDurationError = uploadedMetadata.error
  const durationSeconds =
    sourceMode === 'upload' ? uploadedDuration : (recorder.recording?.seconds ?? null)
  const durationPending =
    sourceMode === 'upload' &&
    Boolean(uploaded) &&
    uploadedDuration === null &&
    !uploadedDurationError
  const durationInvalid =
    durationSeconds === null ||
    durationSeconds < MIN_HUMMING_SECONDS ||
    durationSeconds > MAX_HUMMING_SECONDS ||
    Boolean(uploadedDurationError)
  const canSubmit = Boolean(source) && !durationInvalid && !busy && !sending && !isRecording

  function clearUpload() {
    setUploaded(null)
    setUploadedUrl(null)
    if (fileInputRef.current) {
      fileInputRef.current.value = ''
    }
  }

  function handleSourceModeChange(nextMode: HummingSourceMode) {
    if (nextMode === sourceMode) {
      return
    }
    if (nextMode === 'upload') {
      recorder.reset()
    } else {
      clearUpload()
    }
    setSourceMode(nextMode)
  }

  async function handleRecordClick() {
    if (isRecording) {
      recorder.stop()
      return
    }
    setSourceMode('record')
    clearUpload()
    await recorder.start()
  }

  function handleFile(file: File) {
    setSourceMode('upload')
    recorder.reset()
    setUploaded(file)
    setUploadedUrl(URL.createObjectURL(file))
  }

  function handleFileChange(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0]
    if (!file) {
      return
    }
    handleFile(file)
  }

  async function handleSubmit() {
    if (!source || !canSubmit) {
      return
    }
    setSending(true)
    const ok = await onSubmit(source, title)
    setSending(false)
    if (ok) {
      recorder.reset()
      clearUpload()
      setTitle('')
    }
  }

  return (
    <section
      className="flex flex-col gap-4 rounded-2xl border border-border bg-card p-4 sm:gap-5 sm:p-6"
      aria-labelledby="humming-recorder-title"
    >
      <HummingSourceSelector
        mode={sourceMode}
        disabled={busy || sending || isRecording}
        onChange={handleSourceModeChange}
      />

      {sourceMode === 'record' ? (
        <HummingRecorderMeter
          state={recorder.state}
          elapsed={recorder.elapsed}
          inputLevel={recorder.inputLevel}
          disabled={busy || sending}
          onRecordClick={() => void handleRecordClick()}
        />
      ) : (
        <HummingUploadPanel
          inputRef={fileInputRef}
          disabled={busy || isRecording || sending}
          onFileChange={handleFileChange}
          onFileDrop={handleFile}
        />
      )}

      {sourceMode === 'upload' && (
        <p className="text-sm text-muted">
          Sube un audio corto con tu melodía; detectaremos su ritmo y tonalidad.
        </p>
      )}

      <InspirationPanel
        disabled={busy || sending || isRecording}
        onRecord={() => {
          if (!isRecording) {
            void handleRecordClick()
          }
        }}
      />

      <HummingPreview
        previewUrl={previewUrl}
        sourceLabel={
          uploaded ? uploaded.name : `Tu grabación (${recorder.recording?.seconds ?? 0}s)`
        }
        hasSource={Boolean(recorder.recording || uploaded)}
        onDiscard={() => {
          recorder.reset()
          clearUpload()
        }}
      />

      <HummingSubmitSummary
        sourceName={
          sourceMode === 'upload'
            ? (uploaded?.name ?? null)
            : recorder.recording
              ? 'Tu grabación'
              : null
        }
        durationSeconds={durationSeconds}
        durationPending={durationPending}
        durationError={uploadedDurationError}
        minimumSeconds={MIN_HUMMING_SECONDS}
        maximumSeconds={MAX_HUMMING_SECONDS}
        title={title}
        disabled={busy}
        sending={sending}
        canSubmit={canSubmit}
        errorMessage={recorder.error ?? submitError}
        noCredits={noCredits}
        onTitleChange={setTitle}
        onSubmit={() => void handleSubmit()}
      />
    </section>
  )
}
