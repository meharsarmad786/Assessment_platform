module.exports = {
  theme: {
    extend: {
      container: {
        center: true,
        padding: {
          default: '1rem',
          md: '2rem',
          lg: '4rem',
          xl: '5rem',
        },
      },
      colors: {
        'white': '#ffffff',
        'black': '#000000',
        // Grey used for the main content background.
        'grey': '#edf1f3'
      },
      fontFamily: {
        sans: ['Raleway', 'sans-serif'],
      },
      boxShadow: {
        // Top navbar box shadow.
        header: '0px 10px 30px 20px rgba(0, 0, 0, 0.07)',
        // Emboss styles, e.g. for dashboard card sections
        emboss: '0px 7px 7px 3px rgba(0, 0, 0, 0.05), 0 4px 6px -2px rgba(0, 0, 0, 0.03), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)',
        button: '0px 7px 7px 3px rgba(0, 0, 0, 0.15), 0 4px 6px -2px rgba(0, 0, 0, 0.05), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)'
      },
      borderRadius: {
        md: '0.5rem',
        lg: '1.25rem'
      }
    },
  },
  variants: {},
  plugins: [],
};
