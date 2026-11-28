import { Download, FileMusic } from 'lucide-react'

import type { HummingJob } from '../api/humming.api'

interface HummingResultResourcesProps {
  downloads: HummingJob['downloads']
}

export default function HummingResultResources({ downloads }: HummingResultResourcesProps) {
  if (!downloads.score_musicxml_url && !downloads.melody_midi_url) {
    return null
  }

  return (
    <section className="flex flex-col gap-2" aria-labelledby="humming-resources-title">
      <h3
        id="humming-resources-title"
        className="text-xs font-semibold uppercase tracking-wide text-muted"
      >
        Descargar recursos
      </h3>
      <div className="flex flex-wrap gap-x-4 gap-y-2 text-sm">
        {downloads.score_musicxml_url && (
          <a
            href={downloads.score_musicxml_url}
            download
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg border border-border-strong bg-card-hover px-3 py-2 text-sm font-medium text-white transition-colors hover:border-primary hover:text-primary"
          >
            <FileMusic size={17} className="text-primary" aria-hidden="true" /> Partitura (MusicXML)
          </a>
        )}
        {downloads.melody_midi_url && (
          <a
            href={downloads.melody_midi_url}
            download
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 rounded-lg border border-border-strong bg-card-hover px-3 py-2 text-sm font-medium text-white transition-colors hover:border-primary hover:text-primary"
          >
            <Download size={17} className="text-primary" aria-hidden="true" /> Melodía (MIDI)
          </a>
        )}
      </div>
    </section>
  )
}
