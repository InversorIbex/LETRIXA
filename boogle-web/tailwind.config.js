/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './pages/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        primary: '#06B6D4',    // Teal/Cyan neon
        secondary: '#84CC16',    // Lime green neon
        accent: '#A855F7',      // Purple neon
        pink: '#EC4899',        // Pink neon
      },
    },
  },
  plugins: [],
}

