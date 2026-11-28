import { useCallback, useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Sparkles, TrendingUp } from 'lucide-react'

import { useGlobalAudioPlayer } from '../../../components/player/use-global-audio-player'
import { useAuthStore } from '../../../store/auth.store'
import { toast } from '../../../store/toast.store'
import { getSongPlayUrl } from '../../songs/api/songs.api'
import type { HomeSong } from '../../songs/components/home-song-card'
import { fetchForYouSongs, fetchTrendingSongs } from '../api/home.api'
import InicioHeader from '../components/inicio-header'
import HomeSongRow, { type HomeRowState } from '../components/home-song-row'
import QuickToolsGrid from '../components/quick-tools-grid'
import RecentActivitySection from '../components/recent-activity-section'
import SectionHeader from '../components/section-header'

const INITIAL_ROW: HomeRowState = { songs: [], loading: true, error: false }

export default function InicioPage() {
  const navigate = useNavigate()
  const user = useAuthStore((s) => s.user)
  const [trending, setTrending] = useState<HomeRowState>(INITIAL_ROW)
  const [forYou, setForYou] = useState<HomeRowState>(INITIAL_ROW)
  const [loadingId, setLoadingId] = useState<string | null>(null)
  const playRequestRef = useRef(0)
  const { track, isPlaying, playTrack, pause } = useGlobalAudioPlayer()

  const loadTrending = useCallback(async () => {
    setTrending((current) => ({ ...current, loading: true, error: false }))
    try {
      const songs = await fetchTrendingSongs()
      setTrending({
        loading: false,
        error: false,
        songs: songs.map((s) => ({
          id: s.id,
          title: s.title || 'Sin título',
          subtitle: s.user_name,
          tags: s.tags.map((t) => t.name),
          thumbnailKey: s.thumbnail_s3_key,
        })),
      })
    } catch {
      setTrending({ songs: [], loading: false, error: true })
    }
  }, [])

  const loadForYou = useCallback(async () => {
    setForYou((current) => ({ ...current, loading: true, error: false }))
    try {
      const songs = await fetchForYouSongs()
      setForYou({
        loading: false,
        error: false,
        songs: songs.map((s) => ({
          id: s.id,
          title: s.title || 'Sin título',
          subtitle: s.genre ?? s.mood ?? 'Recomendada para ti',
          tags: s.tags?.map((t) => t.name) ?? [],
          thumbnailUrl: s.thumbnail_url,
          thumbnailKey: s.thumbnail_s3_key,
        })),
      })
    } catch {
      setForYou({ songs: [], loading: false, error: true })
    }
  }, [])

  useEffect(() => {
    void loadTrending()
    void loadForYou()
  }, [loadForYou, loadTrending])

  async function handlePlay(song: HomeSong) {
    const requestId = playRequestRef.current + 1
    playRequestRef.current = requestId
    const trackId = `song:${song.id}`
    if (track?.id === trackId) {
      if (isPlaying) {
        pause()
      } else {
        playTrack(track)
      }
      return
    }
    setLoadingId(song.id)
    try {
      const url = await getSongPlayUrl(song.id)
      if (requestId !== playRequestRef.current) {
        return
      }
      playTrack({ id: trackId, audioUrl: url, title: song.title, subtitle: song.subtitle })
    } catch {
      if (requestId === playRequestRef.current) {
        toast.error('No se pudo reproducir la canción')
      }
    } finally {
      if (requestId === playRequestRef.current) {
        setLoadingId(null)
      }
    }
  }

  const rowProps = { activeId: track?.id, isPlaying, loadingId, onPlay: handlePlay }

  return (
    <div className="min-h-full space-y-8 bg-surface px-4 pb-16 pt-5 text-white sm:space-y-9 sm:px-8 sm:pb-20 sm:pt-7">
      <InicioHeader user={user} onCreate={() => navigate('/create')} />

      <RecentActivitySection
        activeId={track?.id}
        isPlaying={isPlaying}
        loadingId={loadingId}
        onPlay={handlePlay}
      />

      <QuickToolsGrid />

      <section>
        <SectionHeader
          icon={<TrendingUp size={20} aria-hidden="true" />}
          title="Tendencias"
          subtitle="Lo más escuchado de la comunidad"
          actionTo="/community"
        />
        <HomeSongRow
          row={trending}
          emptyTitle="Sin tendencias todavía"
          emptyDescription="Todavía no hay canciones públicas en la comunidad."
          emptyActionLabel="Explorar comunidad"
          emptyActionTo="/community"
          errorIcon={<TrendingUp size={20} aria-hidden="true" />}
          onErrorAction={() => void loadTrending()}
          {...rowProps}
        />
      </section>

      <section>
        <SectionHeader
          icon={<Sparkles size={20} aria-hidden="true" />}
          title="Para ti"
          subtitle="Según tus géneros y estilos favoritos"
          actionTo="/recommendations"
        />
        <HomeSongRow
          row={forYou}
          emptyTitle="Aún sin recomendaciones"
          emptyDescription="Crea canciones con descripción libre para que conozcamos tus gustos."
          emptyActionLabel="Crear primera canción"
          emptyActionTo="/create"
          errorIcon={<Sparkles size={20} aria-hidden="true" />}
          onErrorAction={() => void loadForYou()}
          {...rowProps}
        />
      </section>
    </div>
  )
}
