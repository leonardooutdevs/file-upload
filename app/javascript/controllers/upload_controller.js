import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "dropzone", "preview", "fileName", "uploadingState", "successState"]

  connect() {
    this.element.addEventListener("turbo:submit-start", this._handleSubmitStart.bind(this))
    this.element.addEventListener("turbo:submit-end", this._handleSubmitEnd.bind(this))
  }

  dragover(event) {
    event.preventDefault()
    event.stopPropagation()
    this.dropzoneTarget.classList.add("border-blue-500", "bg-blue-50", "scale-105")
    this.dropzoneTarget.classList.remove("border-gray-300")
  }

  dragleave(event) {
    event.preventDefault()
    event.stopPropagation()
    this.dropzoneTarget.classList.remove("border-blue-500", "bg-blue-50", "scale-105")
    this.dropzoneTarget.classList.add("border-gray-300")
  }

  drop(event) {
    event.preventDefault()
    event.stopPropagation()
    
    this.dropzoneTarget.classList.remove("border-blue-500", "bg-blue-50", "scale-105")
    this.dropzoneTarget.classList.add("border-gray-300")
    
    const files = event.dataTransfer.files
    if (files.length > 0) {
      this.inputTarget.files = files
      this._showFilePreview(files[0])
    }
  }

  browse() {
    this.inputTarget.click()
  }

  fileSelected(event) {
    const file = event.target.files[0]
    if (file) {
      this._showFilePreview(file)
    }
  }

  _showFilePreview(file) {
    this.fileNameTarget.textContent = file.name
    this.previewTarget.classList.remove("hidden")
    this.previewTarget.classList.add("animate-fadeIn")
    
    // Auto-submit form after a brief delay for smooth UX
    setTimeout(() => {
      this.element.requestSubmit()
    }, 800)
  }

  _handleSubmitStart() {
    this.dropzoneTarget.classList.add("hidden")
    this.uploadingStateTarget.classList.remove("hidden")
    this.uploadingStateTarget.classList.add("animate-fadeIn")
  }

  _handleSubmitEnd(event) {
    if (event.detail.success) {
      this.uploadingStateTarget.classList.add("hidden")
      this.successStateTarget.classList.remove("hidden")
      this.successStateTarget.classList.add("animate-fadeIn")
      
      // Smooth transition before redirect
      setTimeout(() => {
        this.successStateTarget.classList.add("animate-fadeOut")
      }, 1500)
    }
  }
}
