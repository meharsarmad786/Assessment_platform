module.exports = {
  theme: {
    extend: {
      container: {
        center: true,
        padding: {
          default: '1rem',
          md: '1rem',
          lg: '2rem',
          xl: '3rem',
        },
      },
      colors: {
        'white': '#ffffff',
        'black': '#000000',
        'green': '#5baf7f',
        'main-bg-grey': '#edf1f3',
        'nav-grey': '#efefef',
        'grey': '#bababa',
        'light-pastel-blue': '#a4dbe8',
        'dark-pastel-blue': '#8bcddc',
        'light-orange': '#fba54b',
        'dark-orange': '#ff8301',
        'light-yellow': '#fde85d',
        'dark-yellow': '#fedd00',
        'light-purple': '#9f74d9',
        'dark-purple': '#9063cd',
        'light-sky-blue': '#38b0ee',
        'dark-sky-blue': '#0085ca',
        'warm-red': '#f9423a',
        'pink': '#f8c7dd',
      },
      fontFamily: {
        sans: ['Raleway', 'sans-serif'],
      },
      boxShadow: {
        inner: 'inset 0 1px 2px 0 rgba(0, 0, 0, 0.2)',
        "inner-radio": 'inset 0 4px 2px 0 rgba(0, 0, 0, 0.4)',
        radio: '0 4px 2px 0 rgba(0, 0, 0, 0.4)',
        // Top navbar box shadow.
        header: '0px 10px 30px 20px rgba(0, 0, 0, 0.07)',
        // Emboss styles, e.g. for dashboard card sections
        emboss: '0px 7px 7px 3px rgba(0, 0, 0, 0.05), 0 4px 6px -2px rgba(0, 0, 0, 0.03), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)',
        // Emboss styles for coloured backgrounds. Slightly more transparent white, darker dark.
        'emboss-colour-bg': '2px 10px 8px 5px rgba(0, 0, 0, 0.1), 0px -5px 8px 5px rgba(255, 255, 255, 0.4)',
        'emboss-slight-colour': '0px 7px 7px 3px rgba(0, 0, 0, 0.15), 0 4px 6px -2px rgba(0, 0, 0, 0.05), 0 -8px 8px 2px rgba(255, 255, 255, 0.15)',
        button: '0px 7px 7px 3px rgba(0, 0, 0, 0.15), 0 4px 6px -2px rgba(0, 0, 0, 0.05), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)'
      },
      borderRadius: {
        md: '0.5rem',
        xmd: '0.8rem',
        lg: '1.25rem'
      }
    },
  },
  variants: { 
    backgroundColor: ['responsive', 'hover', 'focus', 'disabled'],
    cursor: ['responsive', 'hover', 'focus', 'disabled']
  },
  plugins: [],
};
