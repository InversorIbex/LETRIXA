export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          bg:      '#080818',
          card:    '#12122a',
          surface: '#1e1e41',
          accent:  '#1e1e41',
          cyan:    '#2ec4b6',
          pink:    '#e63946',
          amber:   '#ff9f1c',
          blue:    '#63c8ff',
          purple:  '#a78bfa',
          text:    '#eef0f8',
          muted:   'rgba(238,240,248,0.45)',
          gold:    '#fbbf24',
          green:   '#06d6a0',
        },
      },
      fontFamily: {
        display: ['Righteous', 'cursive'],
        body:    ['Nunito', 'sans-serif'],
      },
      boxShadow: {
        'glow-cyan':    '0 0 24px rgba(46,196,182,0.35), 0 0 60px rgba(46,196,182,0.1)',
        'glow-purple':  '0 0 24px rgba(167,139,250,0.3), 0 0 60px rgba(167,139,250,0.08)',
        'glow-blue':    '0 0 20px rgba(99,200,255,0.35), 0 0 60px rgba(99,200,255,0.1)',
        'glow-amber':   '0 0 20px rgba(255,159,28,0.35), 0 0 60px rgba(255,159,28,0.1)',
        'glow-pink':    '0 0 20px rgba(230,57,70,0.35), 0 0 60px rgba(230,57,70,0.1)',
        'glow-green':   '0 0 20px rgba(6,214,160,0.35), 0 0 60px rgba(6,214,160,0.1)',
        'card':         '0 4px 32px rgba(0,0,0,0.5), inset 0 1px 0 rgba(255,255,255,0.06)',
        'card-hover':   '0 8px 36px rgba(0,0,0,0.6), inset 0 1px 0 rgba(255,255,255,0.08)',
      },
      backdropBlur: {
        xs: '4px',
      },
      animation: {
        'tile-select':   'tileSelect 0.15s ease-out',
        'word-found':    'wordFound 0.4s ease-out',
        'shake':         'shake 0.45s ease-out',
        'pulse-glow':    'glow-pulse 4s ease-in-out infinite',
        'float':         'float 4s ease-in-out infinite',
        'timer-pulse':   'timer-pulse 0.8s ease-in-out infinite',
        'glow-breathe':  'glow-breathe 4s ease-in-out infinite',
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
          '0%,100%': { transform: 'translateX(0)' },
          '15%':     { transform: 'translateX(-8px)' },
          '30%':     { transform: 'translateX(7px)' },
          '45%':     { transform: 'translateX(-5px)' },
          '60%':     { transform: 'translateX(4px)' },
          '75%':     { transform: 'translateX(-2px)' },
        },
        'glow-pulse': {
          '0%, 100%': { opacity: '0.4' },
          '50%':      { opacity: '0.9' },
        },
        float: {
          '0%,100%': { transform: 'translateY(0px) rotate(0deg)' },
          '33%':     { transform: 'translateY(-6px) rotate(0.5deg)' },
          '66%':     { transform: 'translateY(-3px) rotate(-0.5deg)' },
        },
        'timer-pulse': {
          '0%,100%': { transform: 'scale(1)' },
          '50%':     { transform: 'scale(1.06)' },
        },
        'glow-breathe': {
          '0%,100%': { opacity: '0.5', transform: 'translateX(-50%) scale(1)' },
          '50%':     { opacity: '1',   transform: 'translateX(-50%) scale(1.08)' },
        },
      },
    },
  },
}
