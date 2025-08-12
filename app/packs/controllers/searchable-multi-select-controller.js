import { Controller } from 'stimulus'
import languages from '../data/languages.json'

// Searchable multi-select that renders chips and hidden inputs for Rails params
export default class extends Controller {
  connect() {
    this.paramName = this.data.get('param_name') || 'staff_survey[languages_spoken][]'
    this.preselected = this._parseSelected(this.data.get('selected'))
    this.selectedValues = new Set(this.preselected)
    this._build()
  }

  _parseSelected(selectedJson) {
    try {
      const parsed = JSON.parse(selectedJson || '[]')
      return Array.isArray(parsed) ? parsed : []
    } catch (_e) {
      return []
    }
  }

  _build() {
    // Wrapper
    const wrapper = document.createElement('div')
    wrapper.className = 'searchable-select-wrapper'

    // Chips container
    const chips = document.createElement('div')
    chips.className = 'searchable-multi-chips mb-2 flex flex-wrap gap-2'

    // Search input
    const input = document.createElement('input')
    input.type = 'text'
    input.className = 'searchable-select-input'
    input.placeholder = 'Search languages...'
    input.addEventListener('input', (e) => this._filter(e.target.value))
    input.addEventListener('focus', () => this._show())
    input.addEventListener('blur', () => setTimeout(() => this._hide(), 200))

    // Dropdown
    const dropdown = document.createElement('div')
    dropdown.className = 'searchable-select-dropdown max-h-64 overflow-auto'
    dropdown.style.display = 'none'

    // Options
    this.optionEls = languages.map((label) => {
      const el = document.createElement('div')
      el.className = 'searchable-select-option'
      el.textContent = label
      el.dataset.value = label
      el.addEventListener('click', () => this._toggle(label))
      dropdown.appendChild(el)
      return el
    })

    // Hidden inputs container
    const hidden = document.createElement('div')

    // Compose
    wrapper.appendChild(chips)
    wrapper.appendChild(input)
    wrapper.appendChild(dropdown)
    wrapper.appendChild(hidden)
    this.element.appendChild(wrapper)

    // Store refs
    this.inputEl = input
    this.dropdownEl = dropdown
    this.chipsEl = chips
    this.hiddenEl = hidden

    // Seed any preselected values
    this.preselected.forEach((v) => this._select(v, { silent: true }))
    this._syncUI()
  }

  _filter(term) {
    const t = (term || '').toLowerCase()
    this.optionEls.forEach((el) => {
      el.style.display = el.textContent.toLowerCase().includes(t) ? 'block' : 'none'
    })
  }

  _show() {
    this.dropdownEl.style.display = 'block'
  }

  _hide() {
    this.dropdownEl.style.display = 'none'
  }

  _toggle(value) {
    if (this.selectedValues.has(value)) {
      this._deselect(value)
    } else {
      this._select(value)
    }
    this._syncUI()
  }

  _select(value, { silent = false } = {}) {
    this.selectedValues.add(value)
    if (!silent) this.inputEl.value = ''
  }

  _deselect(value) {
    this.selectedValues.delete(value)
  }

  _syncUI() {
    // Chips
    this.chipsEl.innerHTML = ''
    Array.from(this.selectedValues).forEach((value) => {
      const chip = document.createElement('span')
      chip.className = 'inline-flex items-center px-2 py-1 rounded-full bg-green-100 text-green-800 text-xs md:text-sm'
      chip.textContent = value
      const x = document.createElement('button')
      x.type = 'button'
      x.className = 'ml-2 text-green-700 hover:text-green-900'
      x.textContent = '×'
      x.addEventListener('click', () => {
        this._deselect(value)
        this._syncUI()
      })
      chip.appendChild(x)
      this.chipsEl.appendChild(chip)
    })

    // Hidden inputs
    this.hiddenEl.innerHTML = ''
    Array.from(this.selectedValues).forEach((value) => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = this.paramName
      input.value = value
      this.hiddenEl.appendChild(input)
    })
  }
}


