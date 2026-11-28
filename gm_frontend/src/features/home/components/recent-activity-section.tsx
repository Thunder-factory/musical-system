import { useCallback, useEffect, useMemo, useState } from 'react'
import { Activity, Clock3, LoaderCircle, Music2, RefreshCw } from 'lucide-react'
import { Link } from 'react-router-dom'

import { EmptyState } from '../../../components/ui'
import { DEFAULT_AUDIO_COVER, isMixExportAudio } from '../../../lib/media-assets'
import { useActiveJobsStore, type ActiveJob } from '../../../store/active-jobs.store'
import { getLibrary } from '../../songs/api/songs.api'
import HomeSongCard, { type HomeSong } from '../../songs/components/home-song-card'

interface RecentActivitySectionProps {
  activeId?: string
  isPlaying: boolean
  loadingId: string | null
  onPlay: (song: HomeSong) => void
}

function mapSong(song: Awaited<ReturnType<typeof getLibrary>>[number]): HomeSong {
  return {
    id: song.id,
    title: song.title || 'Sin título',
    subtitle: song.genre ?? song.mood ?? 'Canción de tu biblioteca',
    tags: song.tags?.map((tag) => tag.name) ?? [],
    thumbnailUrl: isMixExportAudio(song.audio_s3_key) ? DEFAULT_AUDIO_COVER : song.thumbnail_url,
    thumbnailKey: song.thumbnail_s3_key,
  }
}

function formatJobStatus(job: ActiveJob) {
  if (job.status === 'queued') {
    return 'En cola'
  }
  return 'Procesando'
}

function ActiveJobs({ jobs }: { jobs: ActiveJob[] }) {
  if (jobs.length === 0) {
    return null
  }

  return (
    <div className="mb-5 flex flex-col gap-2.5">
      {jobs.map((job) => {
        const progress = Math.min(100, Math.max(0, job.progressPct ?? 0))
        return (
          <div
            key={job.id}
            className="rounded-xl border border-primary-border bg-primary-soft px-4 py-3"
          >
            <div className="flex items-center gap-3">
              <LoaderCircle
                size={17}
                className="shrink-0 animate-spin text-primary"
                aria-hidden="true"
              />
              <div className="min-w-0 flex-1">
                <div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-1 text-sm">
                  <p className="truncate font-semibold text-white">{job.label}</p>
                  <span className="shrink-0 text-xs text-primary">{formatJobStatus(job)}</span>
                </div>
                <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-card-hover">
                  <div
                    className="h-full rounded-full bg-primary transition-[width]"
                    style={{ width: `${progress}%` }}
                  />
                </div>
              </div>
              <Link
                to={job.route}
                className="hidden shrink-0 text-xs font-semibold text-primary hover:underline sm:inline"
              >
                Ver proceso
              </Link>
            </div>
          </div>
        )
      })}
    </div>
  )
}

export default function RecentActivitySection({
  activeId,
  isPlaying,
  loadingId,
  onPlay,
}: RecentActivitySectionProps) {
  const [songs, setSongs] = useState<HomeSong[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(false)
  const allJobs = useActiveJobsStore((state) => state.jobs)
  const jobs = useMemo(
    () => allJobs.filter((job) => job.status === 'queued' || job.status === 'processing'),
    [allJobs]
  )

  const loadSongs = useCallback(async () => {
    setLoading(true)
    setError(false)
    try {
      const library = await getLibrary()
      const recent = [...library]
        .sort((a, b) => Date.parse(b.created_at) - Date.parse(a.created_at))
        .slice(0, 5)
        .map(mapSong)
      setSongs(recent)
    } catch {
      setError(true)
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => {
    void loadSongs()
  }, [loadSongs])

  return (
    <section aria-labelledby="recent-activity-title">
      <div className="mb-4 flex flex-wrap items-end justify-between gap-3">
        <div className="flex items-center gap-2.5">
          <div className="text-primary">
            <Activity size={20} aria-hidden="true" />
          </div>
          <div>
            <h2 id="recent-activity-title" className="text-lg font-bold text-white">
              Actividad reciente
            </h2>
            <p className="text-xs text-muted">Continúa con tus últimas canciones y procesos.</p>
          </div>
        </div>
        <Link to="/library" className="text-xs font-semibold text-primary hover:underline">
          Ver biblioteca
        </Link>
      </div>

      <ActiveJobs jobs={jobs} />

      {loading ? (
        <div
          className="scrollbar-hidden flex gap-3 overflow-x-auto pb-2 sm:gap-4"
          aria-label="Cargando actividad reciente"
        >
          {Array.from({ length: 3 }).map((_, index) => (
            <div
              key={index}
              className="h-[280px] w-[200px] shrink-0 animate-pulse rounded-2xl bg-card-hover"
            />
          ))}
        </div>
      ) : error ? (
        <EmptyState
          icon={<RefreshCw size={20} aria-hidden="true" />}
          title="No se pudo cargar tu actividad"
          description="Comprueba tu conexión e inténtalo nuevamente."
          actionLabel="Reintentar"
          onAction={() => void loadSongs()}
        />
      ) : songs.length === 0 ? (
        <EmptyState
          icon={<Music2 size={20} aria-hidden="true" />}
          title="Todavía no tienes canciones"
          description="Crea tu primera canción para verla aquí y continuar trabajando con ella."
          actionLabel="Crear canción"
          actionTo="/create"
        />
      ) : (
        <div className="scrollbar-hidden flex gap-3 overflow-x-auto pb-2 sm:gap-4">
          {songs.map((song) => (
            <HomeSongCard
              key={song.id}
              song={song}
              onPlay={onPlay}
              isActive={activeId === `song:${song.id}`}
              isPlaying={activeId === `song:${song.id}` && isPlaying}
              isLoading={loadingId === song.id}
            />
          ))}
        </div>
      )}

      {!loading && !error && songs.length > 0 && jobs.length === 0 && (
        <p className="mt-3 flex items-center gap-1.5 text-xs text-muted">
          <Clock3 size={13} aria-hidden="true" />
          Tus procesos activos aparecerán aquí mientras trabajan.
        </p>
      )}
    </section>
  )
}
