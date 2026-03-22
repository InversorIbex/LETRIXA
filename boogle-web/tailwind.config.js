export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          bg:      '#0f0f1a',
          card:    '#1a1a2e',
          surface: '#16213e',
          accent:  '#0f3460',
          cyan:    '#2ec4b6',
          pink:    '#e63946',
          amber:   '#ff9f1c',
          blue:    '#63c8ff',
          text:    '#e8e8f0',
          muted:   'rgba(232,232,240,0.5)',
          gold:    '#ffd700',
        },
      },
      fontFamily: {
        display: ['Righteous', 'cursive'],
        body:    ['Nunito', 'sans-serif'],
      },
      animation: {
        'tile-select': 'tileSelect 0.15s ease-out',
        'word-found':  'wordFound 0.4s ease-out',
        'shake':       'shake 0.3s ease-out',
        'pulse-glow':  'pulseGlow 2s infinite',
        'float':       'float 3s ease-in-out infinite',
      },
      keyframes: {
        tileSelect: {
          '0%':   { transform: 'scale(1)' },
          '50%':  { transform: 'scale(1.15)' },
          '100%': { transform: 'scale(1.05)' },
        },
        wordFound: {
          '0%':   { transform: 'scale(1)', opacity: '1' },
          '50%':  { transform: 'scale(1.1)', opacity: '0.8' },
          '100%': { transform: 'scale(1)', opacity: '1' },
        },
        shake: {
          '0%, 100%': { transform: 'translateX(0)' },
          '20%':      { transform: 'translateX(-6px)' },
          '40%':      { transform: 'translateX(6px)' },
          '60%':      { transform: 'translateX(-4px)' },
          '80%':      { transform: 'translateX(4px)' },
        },
        pulseGlow: {
          '0%, 100%': { boxShadow: '0 0 10px rgba(99,200,255,0.3)' },
          '50%':      { boxShadow: '0 0 25px rgba(99,200,255,0.7)' },
        },
        float: {
          '0%, 100%': { transform: 'translateY(0)' },
          '50%':      { transform: 'translateY(-8px)' },
        },
      },
    },
  },
}
