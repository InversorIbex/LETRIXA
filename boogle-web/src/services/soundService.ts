class SoundService {
  private context: AudioContext | null = null
  enabled: boolean

  constructor() {
    this.enabled = localStorage.getItem('sound_enabled') !== 'false'
  }

  init() {
    if (this.context) return
    try {
      this.context = new AudioContext()
    } catch (e) {
      // AudioContext not available
    }
  }

  setEnabled(enabled: boolean) {
    this.enabled = enabled
    localStorage.setItem('sound_enabled', String(enabled))
  }

  playTileSelect() {
    this.playTone(800, 0.04, 0.06, 'sine', 0.12)
  }

  playWordFound(wordLength: number) {
    const baseFreq = 440 + (wordLength - 3) * 80
    this.playTone(baseFreq, 0.3, 0.12, 'sine', 0.4)
    setTimeout(() => this.playTone(baseFreq * 1.25, 0.2, 0.1, 'sine', 0.3), 100)
    setTimeout(() => this.playTone(baseFreq * 1.5, 0.15, 0.15, 'sine', 0.2), 200)
  }

  playInvalid() {
    this.playTone(300, 0.3, 0.08, 'sawtooth', 0.2)
    setTimeout(() => this.playTone(200, 0.2, 0.1, 'sawtooth', 0.15), 100)
  }

  playGameEnd() {
    ;[523, 659, 784, 1047].forEach((freq, i) => {
      setTimeout(() => this.playTone(freq, 0.25, 0.15, 'sine', 0.3), i * 120)
    })
  }

  playCountdown() {
    this.playTone(1000, 0.12, 0.06, 'square', 0.1)
  }

  playTimeWarning() {
    this.playTone(600, 0.2, 0.08, 'sine', 0.15)
    setTimeout(() => this.playTone(500, 0.15, 0.08, 'sine', 0.1), 150)
  }

  private playTone(
    frequency: number,
    volume: number,
    duration: number,
    type: OscillatorType,
    fadeTime: number
  ) {
    if (!this.enabled || !this.context) return
    try {
      const oscillator = this.context.createOscillator()
      const gainNode = this.context.createGain()
      oscillator.connect(gainNode)
      gainNode.connect(this.context.destination)
      oscillator.type = type
      oscillator.frequency.setValueAtTime(frequency, this.context.currentTime)
      gainNode.gain.setValueAtTime(volume, this.context.currentTime)
      gainNode.gain.exponentialRampToValueAtTime(
        0.001,
        this.context.currentTime + duration + fadeTime
      )
      oscillator.start(this.context.currentTime)
      oscillator.stop(this.context.currentTime + duration + fadeTime)
    } catch (e) {
      // Silenciar errores de audio
    }
  }
}

export const soundService = new SoundService()
