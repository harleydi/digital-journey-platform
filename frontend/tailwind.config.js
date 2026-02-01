/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,jsx}",
  ],
  theme: {
    extend: {
      colors: {
        fortune: {
          navy: '#1e4a7a',
          blue: '#2b6ba8',
          'blue-light': '#4a90c8',
          green: '#7bc143',
          gray: '#9b9b9b',
          'gray-light': '#e8e8e8',
          dark: '#333333',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
}
