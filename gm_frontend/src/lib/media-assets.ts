export const DEFAULT_AUDIO_COVER = '/Album-Cover.png'

export function isMixExportAudio(audioS3Key?: string | null): boolean {
  return audioS3Key?.startsWith('mix-exports/') ?? false
}
