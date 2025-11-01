import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["carousel"];

  connect() {
    // listen for turbo's events on the the turbo-frame
    this.element.addEventListener(
      "turbo:before-frame-render",
      this.savePosition.bind(this),
    );
    this.element.addEventListener(
      "turbo:frame-render",
      this.restorePosition.bind(this),
    );
  }

  disconnect() {
    // remove listeners when the controller is disconnected
    this.element.removeEventListener(
      "turbo:before-frame-render",
      this.savePosition.bind(this),
    );
    this.element.removeEventListener(
      "turbo:frame-render",
      this.restorePosition.bind(this),
    );
  }

  // this function runs just before turbo replaces the content
  savePosition() {
    if (this.hasCarouselTarget) {
      // We save the scroll position on the frame element itself using a data attribute
      this.element.dataset.scrollPosition = this.carouselTarget.scrollLeft;
    }
  }

  // this function runs just after turbo has inserted the new content
  restorePosition() {
    if (this.hasCarouselTarget && this.element.dataset.scrollPosition) {
      // We read the saved position and apply it to the new carousel div
      this.carouselTarget.scrollLeft = this.element.dataset.scrollPosition;
    }
  }
}
