import type { HummingJob, HummingVersion } from '../api/humming.api'
import { HummingVersionCard } from './humming-version-card'

interface HummingInitialVersionsProps {
  job: HummingJob
  versions: HummingVersion[]
  activeTrackId?: string
  isPlaying: boolean
  choosing: number | null
  onPlay: (version: HummingVersion) => void
  onChoose: (version: HummingVersion) => void
}

export default function HummingInitialVersions({
  job,
  versions,
  activeTrackId,
  isPlaying,
  choosing,
  onPlay,
  onChoose,
}: HummingInitialVersionsProps) {
  return (
    <section className="flex flex-col gap-2.5" aria-labelledby="humming-initial-versions-title">
      <div>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h3 id="humming-initial-versions-title" className="text-sm font-semibold text-white">
            Versiones iniciales
          </h3>
          <span className="text-xs text-muted">
            {versions.length} {versions.length === 1 ? 'versión' : 'versiones'}
          </span>
        </div>
        <p className="mt-1 text-xs text-muted">
          Escucha las opciones generadas y elige la que mejor conserve tu melodía.
        </p>
        {job.chosen_version !== null && (
          <p className="mt-2 text-xs font-medium text-success">
            Versión {job.chosen_version} guardada en tu biblioteca.
          </p>
        )}
      </div>
      <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2 sm:gap-3 lg:grid-cols-3 xl:grid-cols-3 2xl:grid-cols-4">
        {versions.map((version) => (
          <HummingVersionCard
            key={version.number}
            job={job}
            version={version}
            playing={activeTrackId === `humming:${job.id}:${version.number}` && isPlaying}
            choosing={choosing === version.number}
            onPlay={() => onPlay(version)}
            onChoose={() => onChoose(version)}
          />
        ))}
      </div>
    </section>
  )
}
