module.exports = {
  mode: 'jit',
  purge: {
    content: [
      './app/views/**/*.html.{haml,erb}',
      './app/helpers/**/*.rb',
      './app/assets/javascripts/**/*.js',
      './app/packs/**/*.{js,scss}',
    ],
    options: {
      // Modified extractor for HAML as per
      // <https://medium.com/expected-behavior/purgecss-extractors-for-haml-a9dfe23a3504>
      defaultExtractor: content => content.match(/[^<>"{\.'`\s]*[^<>"{\.'`\s:]/g) || []
    }
  },
  theme: {
    extend: {
      container: {
        center: true,
        padding: {
          DEFAULT: '0.75rem',
          md: '1rem',
          lg: '2rem',
          xl: '3rem',
        },
      },
      colors: {
        white: {
          DEFAULT: '#ffffff',
        },
        black: {
          DEFAULT: '#000000',
        },
        grey: {
          DEFAULT: '#bababa',
          'light': '#d4d4d4',
          'light-bg': '#f7f8fa',
          'main': '#cecece',
          'main-bg': '#F9FAFB',
          'medium-bg': '#e1e5e6',
          'nav': '#efefef',
          'signup-steps-bg': '#c8d0d5',
          'signup-steps-text': '#9caab2',
          'text': '#727070',

          // New V2 colours from style guide in Figma.
          'cta': '#18181B',
          '1': '#6B7280',
          '2': '#9C9EA5',
          '3': '#C5CFD6',
          '4': '#DAE1E8',
          '5': '#E5E7EB',
          '6': '#5A5856',
          'library-bg': '#151515',
          'side-nav-bg': '#0D0D0D'
        },
        red: {
          DEFAULT: '#FF3B30',
          'score': '#f9423a'
        },
        orange: {
          'light-pastel': '#fff8f3',
          'light': '#fba54b',
          'dark': '#ff9500',
          'score': '#ff8200',
          'severity': '#f8903c'
        },
        yellow: {
          'light': '#fde85d',
          'dark': '#fedd00',
        },
        green: {
          DEFAULT: '#5baf7f',
          'score': '#5baf7f'
        },
        blue: {
          'light-sky': '#38b0ee',
          'dark-sky': '#0085ca',
          'light-pastel': '#a4dbe8',
          'dark-pastel': '#8bcddc',
          'score': '#a4dbe8',
          'highlight': '#e5f0ff',
          'highlighted-copy': '#0066ff'
        },
        purple: {
          'light': '#9f74d9',
          'dark': '#9063cd',
          'darker': '#674792'
        },
        pink: {
          DEFAULT: '#f8c7dd',
        }
      },
      fontFamily: {
        sans: ['Inter', 'sans-serif'],
        brand: ['Raleway', 'sans-serif'],
        number: ['Roboto', 'sans-serif']
      },
      fontSize: {
        'tiny': ['7.44px', '7.44px'],
        '3xs': ['10px', '10px'],
        '2xs': ['11px', '14px'],
      },
      width: {
        '1-2': '50%',
        '1-3': '33.333333%',
        '2-3': '66.666666%',
        '1-4': '25%',
        '1-5': '20%',
        '2-5': '40%',
        '3-5': '60%',
        '4-5': '80%',
        '5-6': '83.333333%',
        '1-6': '16.666667%'
      },
      minWidth: {
        '5': '1.25rem',
        '6': '1.5rem',
        '7': '1.75rem',
        '8': '2rem',
        '14': '14rem',
        '18': '18rem'
      },
      maxWidth: {
        '18': '18rem'
      },
      boxShadow: {
        bottom: '0px 4px 6px 0px rgba(0, 0, 0, 0.03)',
        comment: '0px 5px 20px 10px rgba(0, 0, 0, 0.3), 0 5px 10px -2px rgba(0, 0, 0, 0.1)',
        inner: 'inset 0 1px 2px 0 rgba(0, 0, 0, 0.2)',
        'inner-lg': 'inset 0 3px 12px 0 rgba(0, 0, 0, 0.1)',
        'inner-radio': 'inset 0 3px 4px 0 rgba(0, 0, 0, 0.4)',
        'inner-field-left': 'inset 4px 0px 15px 0px rgba(0, 0, 0, 0.2)',
        // Radio button shadow.
        radio: '0 3px 2px 0 rgba(0, 0, 0, 0.4)',
        // Radio button shadow, for smaller buttons.
        'radio-sm': '0 2px 2px 0 rgba(0, 0, 0, 0.4)',
        // Top navbar box shadow.
        header: '0px 10px 30px 20px rgba(0, 0, 0, 0.07)',
        // Emboss styles, e.g. for dashboard card sections
        emboss: '0px 7px 7px 3px rgba(0, 0, 0, 0.05), 0 4px 6px -2px rgba(0, 0, 0, 0.03), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)',
        // Emboss styles for light backgrounds. Slightly more transparent white, & darker dark.
        'emboss-light-bg': '2px 10px 8px 5px rgba(0, 0, 0, 0.1), 0px -5px 8px 5px rgba(255, 255, 255, 0.4)',
        // Emboss styles for dark coloured backgrounds, e.g. the assessment purple.
        'emboss-dark-bg': '0px 7px 7px 3px rgba(0, 0, 0, 0.15), 0 4px 6px -2px rgba(0, 0, 0, 0.05), 0 -6px 6px 2px rgba(255, 255, 255, 0.15)',
        // Emboss styles for dark coloured backgrounds for smaller items & screens, so the spread is less.
        'emboss-dark-bg-sm': '0px 4px 4px 2px rgba(0, 0, 0, 0.15), 0 3px 5px -2px rgba(0, 0, 0, 0.05), 0 -4px 4px 1px rgba(255, 255, 255, 0.15)',
        button: '0px 7px 7px 3px rgba(0, 0, 0, 0.15), 0 4px 6px -2px rgba(0, 0, 0, 0.05), 0 -8px 8px 2px rgba(255, 255, 255, 0.75)',
        'button-sm': '0px 4px 4px 2px rgba(0, 0, 0, 0.15), 0 2px 4px -1px rgba(0, 0, 0, 0.05), 0 -5px 5px 1px rgba(255, 255, 255, 0.75)',
        results: '0 4px 6px 0px rgba(0, 0, 0, 0.1), 0 -4px 6px 0 rgba(255, 255, 255, 0.5)',
        // Shadow styles for the assessment section questions container.
        'section-questions': '0px 10px 20px 10px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05)',
        // Embossed shadow for smaller details like the employee score bar and recommended resouces.
        'emboss-details': '-6px -4px 3px 0px rgb(255 255 255), 0px -7px 4px -2px rgb(255 255 255), 8px 3px 8px 0px rgba(0, 0, 0, 0.1), 3px 6px 4px 1px rgba(0, 0, 0, 0.08)',
        'emboss-details-sm': '-4px -4px 3px 0px rgb(255 255 255), 0px -5px 3px -2px rgb(255 255 255), 5px 3px 8px 0px rgba(0, 0, 0, 0.1), 1px 4px 4px 1px rgba(0, 0, 0, 0.08)'
      },
      spacing: {
        '2px': '2px',
        '5px': '5px',
        '15px': '15px',
        '18px': '18px',
        '7': '1.75rem',
        '14': '3.5rem'
      },
      backgroundOpacity: {
        '5': '0.05'
      },
      transitionProperty: {
       'left': 'left',
       'right': 'right'
      },
      zIndex: {
        '-1': '-1',
      }
    },
  },
  // We added 'disabled' to the list of pseudo-class variants.
  // TailwindCSS doesn't include any :disabled styles by default.
  // https://tailwindcss.com/docs/pseudo-class-variants/
  variants: {
    backgroundColor: ['responsive', 'hover', 'focus', 'disabled'],
    backgroundOpacity: ['responsive', 'hover', 'focus', 'disabled'],
    cursor: ['responsive', 'hover', 'focus', 'disabled']
  },
  plugins: [
    require('@tailwindcss/line-clamp'),
    require('@tailwindcss/aspect-ratio')
  ]
};
