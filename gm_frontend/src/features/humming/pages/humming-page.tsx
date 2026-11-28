import { useEffect, useRef, useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { useNavigate } from 'react-router-dom'

import { refreshAuthBalance, useActiveJobsStore } from '../../../store/active-jobs.store'
import { toast } from '../../../store/toast.store'
import {
  getHummingErrorMessage,
  getHummingJobs,
  isHummingJobActive,
  isNoCreditsError,
  uploadHumming,
} from '../api/humming.api'
import HummingHistory from '../components/humming-history'
import HummingPageHeader from '../components/humming-page-header'
import HummingRecorderCard from '../components/humming-recorder-card'
import HummingStepGuide from '../components/humming-step-guide'
import { useHummingJob } from '../hooks/useHummingJob'

export default function HummingPage() {
  const navigate = useNavigate()
  const [activeJobId, setActiveJobId] = useState<string | null>(null)
  const [submitError, setSubmitError] = useState<string | null>(null)
  const [noCredits, setNoCredits] = useState(false)
  const recoveredRef = useRef(false)
  const finishedJobRef = useRef<string | null>(null)

  const upsertJob = useActiveJobsStore((s) => s.upsertJob)
  const removeJob = useActiveJobsStore((s) => s.removeJob)

  const { job } = useHummingJob(activeJobId)
  const { data: history = [], refetch } = useQuery({
    queryKey: ['humming-jobs'],
    queryFn: getHummingJobs,
  })

  useEffect(() => {
    if (!recoveredRef.current && !activeJobId && history.length > 0) {
      recoveredRef.current = true
      setActiveJobId(history[0].id)
    }
  }, [activeJobId, history])

  useEffect(() => {
    if (job?.status) {
      void refetch()
    }
  }, [job?.status, refetch])

  useEffect(() => {
    if (!job) {
      return
    }
    if (isHummingJobActive(job)) {
      upsertJob({
        id: `humming:${job.id}`,
        kind: 'humming',
        label: job.title || 'Tarareo',
        route: '/humming',
        status: job.status === 'queued' ? 'queued' : 'processing',
        progressPct: job.progress,
      })
    } else {
      removeJob(`humming:${job.id}`)
      if (finishedJobRef.current !== job.id && job.status === 'completed') {
        finishedJobRef.current = job.id
        void refreshAuthBalance()
      }
    }
  }, [job, removeJob, upsertJob])

  const busy = Boolean(job && ['queued', 'processing'].includes(job.status))

  async function handleSubmit(file: File, title: string): Promise<boolean> {
    setSubmitError(null)
    setNoCredits(false)
    try {
      const created = await uploadHumming(file, title)
      recoveredRef.current = true
      finishedJobRef.current = null
      setActiveJobId(created.id)
      upsertJob({
        id: `humming:${created.id}`,
        kind: 'humming',
        label: created.title || 'Tarareo',
        route: '/humming',
        status: 'queued',
      })
      void refetch()
      void refreshAuthBalance()
      toast.info('Tarareo enviado', 'Estamos detectando tu melodía.')
      return true
    } catch (error) {
      setNoCredits(isNoCreditsError(error))
      setSubmitError(
        isNoCreditsError(error)
          ? 'No tienes créditos suficientes.'
          : getHummingErrorMessage(error, 'No se pudo enviar el tarareo. Intenta de nuevo.')
      )
      return false
    }
  }

  return (
    <div className="flex flex-col gap-4 px-4 pb-20 pt-6 sm:gap-6 sm:px-8">
      <HummingPageHeader />

      <HummingStepGuide />

      <div className="flex flex-col gap-4 sm:gap-6 xl:grid xl:grid-cols-[minmax(0,3fr)_minmax(20rem,1.4fr)] xl:items-start">
        <div className="min-w-0 xl:max-w-3xl">
          <HummingRecorderCard
            busy={busy}
            onSubmit={handleSubmit}
            submitError={submitError}
            noCredits={noCredits}
          />
        </div>

        <div className="min-w-0">
          <HummingHistory
            jobs={history}
            activeJobId={activeJobId}
            onSelect={(id) => navigate(`/humming/${id}`)}
          />
        </div>
      </div>
    </div>
  )
}
