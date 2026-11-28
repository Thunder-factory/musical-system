import { RefreshCw, Sparkles } from 'lucide-react'

import { Button } from '../../../components/ui'

interface ForYouPageHeaderProps {
  refreshing: boolean
  showAction?: boolean
  onRefresh: () => void
}

export default function ForYouPageHeader({
  refreshing,
  showAction = true,
  onRefresh,
}: ForYouPageHeaderProps) {
  return (
    <header className="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <Sparkles size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">Recomendaciones</span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">Para ti</h1>
        <p className="mt-1 max-w-2xl text-sm text-muted">Descubre canciones según tus gustos.</p>
      </div>
      {showAction && (
        <Button
          variant="secondary"
          size="sm"
          loading={refreshing}
          leftIcon={<RefreshCw size={14} />}
          onClick={onRefresh}
        >
          {refreshing ? 'Actualizando...' : 'Actualizar'}
        </Button>
      )}
    </header>
  )
}
