import { RotateCcw } from 'lucide-react'

import { Button } from '../../../components/ui'
interface HummingPreviewProps {
  previewUrl: string | null
  sourceLabel: string
  hasSource: boolean
  onDiscard: () => void
}

export default function HummingPreview({
  previewUrl,
  sourceLabel,
  hasSource,
  onDiscard,
}: HummingPreviewProps) {
  return (
    <>
      {previewUrl && (
        <div className="flex flex-col gap-2">
          <div className="flex items-center justify-between gap-3">
            <p className="min-w-0 truncate text-sm font-medium text-white">{sourceLabel}</p>
            {hasSource && (
              <Button
                variant="ghost"
                size="sm"
                onClick={onDiscard}
                leftIcon={<RotateCcw size={14} aria-hidden="true" />}
              >
                Descartar
              </Button>
            )}
          </div>
          <audio controls src={previewUrl} className="w-full" />
        </div>
      )}
      {hasSource && !previewUrl && (
        <div className="flex items-center justify-end">
          <Button
            variant="ghost"
            size="sm"
            onClick={onDiscard}
            leftIcon={<RotateCcw size={14} aria-hidden="true" />}
          >
            Descartar
          </Button>
        </div>
      )}
    </>
  )
}
