import { FormField, Input, Textarea } from '../../../components/ui'
import type { CreateMode } from '../lib/create-song-options'

interface CreateContentFieldsProps {
  mode: CreateMode
  description: string
  prompt: string
  lyrics: string
  describedLyrics: string
  disabled: boolean
  onDescriptionChange: (value: string) => void
  onPromptChange: (value: string) => void
  onLyricsChange: (value: string) => void
  onDescribedLyricsChange: (value: string) => void
}

export default function CreateContentFields({
  mode,
  description,
  prompt,
  lyrics,
  describedLyrics,
  disabled,
  onDescriptionChange,
  onPromptChange,
  onLyricsChange,
  onDescribedLyricsChange,
}: CreateContentFieldsProps) {
  return (
    <>
      {mode === 'description' ? (
        <FormField
          label="Describe tu canción"
          hint="Cuenta la escena, emoción o historia."
          required
        >
          <Textarea
            value={description}
            onChange={(event) => onDescriptionChange(event.target.value)}
            placeholder="Ej. Un viaje nocturno entre soledad y esperanza con sintetizadores cálidos..."
            rows={4}
            disabled={disabled}
          />
        </FormField>
      ) : (
        <FormField label="Estilo musical" hint="Combina estilos e instrumentos.">
          <Input
            value={prompt}
            onChange={(event) => onPromptChange(event.target.value)}
            placeholder="Ej. Synthwave oscuro con bajo potente..."
            disabled={disabled}
          />
        </FormField>
      )}

      {mode === 'exact_lyrics' && (
        <FormField label="Tu letra" hint="La música se adaptará exactamente a esta letra." required>
          <Textarea
            value={lyrics}
            onChange={(event) => onLyricsChange(event.target.value)}
            placeholder="Escribe aquí la letra completa..."
            rows={6}
            disabled={disabled}
          />
        </FormField>
      )}

      {mode === 'auto_lyrics' && (
        <FormField label="Idea para la letra" hint="Tema, historia o mensaje." required>
          <Textarea
            value={describedLyrics}
            onChange={(event) => onDescribedLyricsChange(event.target.value)}
            placeholder="Ej. Dos personas se separan, pero esperan reencontrarse bajo las estrellas..."
            rows={4}
            disabled={disabled}
          />
        </FormField>
      )}
    </>
  )
}
