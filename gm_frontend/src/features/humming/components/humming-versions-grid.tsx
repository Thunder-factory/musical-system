import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useGlobalAudioPlayer } from '../../../components/player/use-global-audio-player'
import { toast } from '../../../store/toast.store'
import {
  chooseHummingVersion,
  getHummingErrorMessage,
  type HummingJob,
  type HummingVersion,
} from '../api/humming.api'
import { formatSeconds, styleLabel } from '../lib/humming-constants'
import EnhancePanel from './enhance-panel'
import { HummingAiProgress, HummingInitialProgress } from './humming-progress-banner'
import HummingInitialVersions from './humming-initial-versions'
import HummingResultStatus from './humming-result-status'
import HummingResultResources from './humming-result-resources'
import MelodyChart from './melody-chart'

interface HummingVersionsGridProps {
  job: HummingJob
  onChosen: () => void
  onEnhanceRequested: () => void
  refresh: () => Promise<HummingJob | null>
}

export default function HummingVersionsGrid({
  job,
  onChosen,
  onEnhanceRequested,
  refresh,
}: HummingVersionsGridProps) {
  const { track, isPlaying, playTrack, pause } = useGlobalAudioPlayer()
  const [choosing, setChoosing] = useState<number | null>(null)
  const [chooseError, setChooseError] = useState<string | null>(null)

  const working = job.status === 'queued' || job.status === 'processing'

  if (working && job.versions.length === 0) {
    return <HummingInitialProgress job={job} />
  }

  if (job.status === 'failed') {
    return <HummingResultStatus job={job} />
  }

  async function handlePlay(version: HummingVersion) {
    const trackId = `humming:${job.id}:${version.number}`
    if (track?.id === trackId && isPlaying) {
      pause()
      return
    }
    const fresh = await refresh().catch(() => null)
    const latest = fresh?.versions.find((item) => item.number === version.number) ?? version
    const conIa = latest.ai?.status === 'completed' && latest.ai.audio_url
    playTrack({
      id: trackId,
      audioUrl: conIa ? (latest.ai?.audio_url as string) : latest.audio_url,
      title: job.title || 'Tu tarareo',
      subtitle: `${styleLabel(version.style)}${conIa ? ' · producida con IA' : ''}`,
      coverUrl: conIa ? latest.ai?.cover_url : null,
    })
  }

  async function handleChoose(version: HummingVersion) {
    setChoosing(version.number)
    setChooseError(null)
    try {
      await chooseHummingVersion(job.id, version.number, job.title)
      await refresh()
      toast.success('Versión guardada en tu biblioteca')
      onChosen()
    } catch (error) {
      setChooseError(getHummingErrorMessage(error, 'No se pudo guardar la versión.'))
    } finally {
      setChoosing(null)
    }
  }

  const meta = job.metadata

  return (
    <div className="flex flex-col gap-5">
      <HummingResultStatus job={job} />
      <HummingAiProgress job={job} />

      {(meta.bpm !== undefined ||
        meta.tonalidad ||
        (meta.acordes && meta.acordes.length > 0) ||
        meta.duracionCancionSegundos !== undefined) && (
        <dl className="flex flex-wrap gap-2 text-xs" aria-label="Detalles de la melodía">
          {meta.bpm !== undefined && (
            <div className="rounded-lg border border-border-strong bg-card-hover px-3 py-2">
              <dt className="text-muted">Tempo</dt>
              <dd className="font-medium text-white">{Math.round(meta.bpm)} BPM</dd>
            </div>
          )}
          {meta.tonalidad && (
            <div className="rounded-lg border border-border-strong bg-card-hover px-3 py-2">
              <dt className="text-muted">Tonalidad</dt>
              <dd className="font-medium text-white">{meta.tonalidad}</dd>
            </div>
          )}
          {meta.acordes && meta.acordes.length > 0 && (
            <div className="rounded-lg border border-border-strong bg-card-hover px-3 py-2">
              <dt className="text-muted">Acordes</dt>
              <dd className="font-medium text-white">{meta.acordes.join(' · ')}</dd>
            </div>
          )}
          {meta.duracionCancionSegundos !== undefined && (
            <div className="rounded-lg border border-border-strong bg-card-hover px-3 py-2">
              <dt className="text-muted">Duración</dt>
              <dd className="font-medium text-white">
                {formatSeconds(Math.round(meta.duracionCancionSegundos))}
              </dd>
            </div>
          )}
        </dl>
      )}

      {meta.grafico && <MelodyChart chart={meta.grafico} />}

      {job.versions.length > 0 ? (
        <HummingInitialVersions
          job={job}
          versions={job.versions}
          activeTrackId={track?.id}
          isPlaying={isPlaying}
          choosing={choosing}
          onPlay={(version) => void handlePlay(version)}
          onChoose={(version) => void handleChoose(version)}
        />
      ) : (
        <div className="rounded-xl border border-border bg-card-hover px-4 py-5" role="status">
          <p className="text-sm font-medium text-white">No hay versiones disponibles todavía.</p>
          <p className="mt-1 text-xs text-muted">
            Vuelve a intentarlo más tarde o crea un nuevo tarareo.
          </p>
        </div>
      )}

      {chooseError && (
        <p className="text-sm text-error" role="alert">
          {chooseError}
        </p>
      )}

      {job.song_id && (
        <p className="text-sm text-muted">
          Guardamos tu versión elegida.{' '}
          <Link to="/library" className="text-primary underline hover:text-primary-hover">
            Ver en la biblioteca
          </Link>
        </p>
      )}

      <HummingResultResources downloads={job.downloads} />

      {job.status === 'completed' && (
        <div className="border-t border-border-strong/60 pt-5">
          <EnhancePanel
            job={job}
            refresh={refresh}
            onRequested={onEnhanceRequested}
            versionLabel={(number) => {
              const version = job.versions.find((item) => item.number === number)
              return `${number} (${styleLabel(version?.style)})`
            }}
          />
        </div>
      )}
    </div>
  )
}
