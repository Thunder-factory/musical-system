import { useEffect, useRef } from 'react'
import { ArrowLeft, LoaderCircle } from 'lucide-react'
import { Link, useParams } from 'react-router-dom'

import { Badge, type BadgeVariant } from '../../../components/ui'
import { refreshAuthBalance, useActiveJobsStore } from '../../../store/active-jobs.store'
import { isHummingJobActive, type HummingJob } from '../api/humming.api'
import HummingVersionsGrid from '../components/humming-versions-grid'
import { useHummingJob } from '../hooks/useHummingJob'
import { STATUS_LABELS, styleLabel } from '../lib/humming-constants'

function statusVariant(status: HummingJob['status']): BadgeVariant {
  if (status === 'completed') {
    return 'success'
  }
  if (status === 'failed') {
    return 'error'
  }
  return status === 'processing' ? 'primary' : 'warning'
}

function formatCreatedAt(value: string) {
  return new Intl.DateTimeFormat('es', {
    dateStyle: 'medium',
  }).format(new Date(value))
}

export default function HummingResultPage() {
  const { jobId } = useParams<{ jobId: string }>()
  const upsertJob = useActiveJobsStore((state) => state.upsertJob)
  const removeJob = useActiveJobsStore((state) => state.removeJob)
  const { job, loading, refresh, resume } = useHummingJob(jobId ?? null)
  const finishedJobRef = useRef<string | null>(null)
  const completedEnhancementsRef = useRef<Set<string>>(new Set())

  useEffect(() => {
    finishedJobRef.current = null
    completedEnhancementsRef.current.clear()
  }, [jobId])

  useEffect(() => {
    if (!job) {
      return
    }

    let shouldRefreshBalance = false
    if (isHummingJobActive(job)) {
      upsertJob({
        id: `humming:${job.id}`,
        kind: 'humming',
        label: job.title || 'Tarareo',
        route: `/humming/${job.id}`,
        status: job.status === 'queued' ? 'queued' : 'processing',
        progressPct: job.progress,
      })
    } else {
      removeJob(`humming:${job.id}`)
      if (job.status === 'completed' && finishedJobRef.current !== job.id) {
        finishedJobRef.current = job.id
        shouldRefreshBalance = true
      }
    }

    for (const enhancement of job.enhancements) {
      if (enhancement.status === 'completed') {
        if (!completedEnhancementsRef.current.has(enhancement.id)) {
          completedEnhancementsRef.current.add(enhancement.id)
          shouldRefreshBalance = true
        }
      }
    }

    if (shouldRefreshBalance) {
      void refreshAuthBalance()
    }
  }, [job, removeJob, upsertJob])

  if (!jobId) {
    return <p className="p-8 text-sm text-muted">No se indicó un tarareo.</p>
  }

  return (
    <div className="flex flex-col gap-5 px-4 pb-20 pt-6 sm:px-8">
      <Link
        to="/humming"
        className="inline-flex w-fit items-center gap-2 text-sm text-muted transition-colors hover:text-white"
      >
        <ArrowLeft size={16} aria-hidden="true" />
        Volver
      </Link>

      <header className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
        <div className="min-w-0">
          <h1 className="mt-1 truncate text-2xl font-bold tracking-tight text-white sm:text-3xl">
            {job?.title?.trim() || 'Tu tarareo'}
          </h1>
          <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted">
            {job && <span>Creado el {formatCreatedAt(job.created_at)}</span>}
            {job?.metadata.estilo && <span>Estilo: {styleLabel(job.metadata.estilo)}</span>}
            {job && (job.status === 'queued' || job.status === 'processing') && (
              <span>{job.progress}% completado</span>
            )}
          </div>
        </div>
        {job && (
          <Badge variant={statusVariant(job.status)} className="w-fit shrink-0">
            {STATUS_LABELS[job.status]}
          </Badge>
        )}
      </header>

      <div className="min-w-0">
        {job ? (
          <HummingVersionsGrid
            job={job}
            refresh={refresh}
            onChosen={() => void refresh()}
            onEnhanceRequested={() => {
              resume()
              void refreshAuthBalance()
            }}
          />
        ) : loading ? (
          <p className="inline-flex items-center gap-2 text-sm text-muted" aria-live="polite">
            <LoaderCircle size={16} className="animate-spin" aria-hidden="true" />
            Cargando resultado…
          </p>
        ) : (
          <p className="text-sm text-muted">No se encontró este tarareo.</p>
        )}
      </div>
    </div>
  )
}
