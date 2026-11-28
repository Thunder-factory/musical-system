import { Coins, CreditCard, Languages } from 'lucide-react'

interface TranslationPageHeaderProps {
  balance: number
  cost: number
}

export default function TranslationPageHeader({ balance, cost }: TranslationPageHeaderProps) {
  return (
    <header className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
      <div>
        <div className="flex items-center gap-2 text-primary">
          <Languages size={18} aria-hidden="true" />
          <span className="text-xs font-semibold uppercase tracking-[0.16em]">Doblaje musical</span>
        </div>
        <h1 className="mt-1 text-2xl font-bold tracking-tight text-white sm:text-3xl">
          Traducciones
        </h1>
        <p className="mt-1 text-sm text-muted">
          Dobla un video musical a otro idioma conservando la voz y el tono del cantante.
        </p>
      </div>

      <div className="flex flex-wrap items-center gap-2 text-xs">
        <div className="flex h-9 items-center gap-1.5 rounded-lg border border-border bg-card px-3">
          <Coins size={15} className="text-primary" aria-hidden="true" />
          <span className="text-muted">Saldo</span>
          <span className="font-semibold tabular-nums text-white">{balance}</span>
        </div>
        <div className="flex h-9 items-center gap-1.5 rounded-lg border border-primary-border bg-primary-soft px-3">
          <CreditCard size={15} className="text-primary" aria-hidden="true" />
          <span className="text-muted">Costo</span>
          <span className="font-semibold tabular-nums text-white">{cost}</span>
          <span className="text-muted">créditos</span>
        </div>
      </div>
    </header>
  )
}
