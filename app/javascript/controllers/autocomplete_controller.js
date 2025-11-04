// app/javascript/controllers/autocomplete_controller.js (CORRECTED)
import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "stimulus-use";

export default class extends Controller {
  static targets = ["input", "results"];
  static debounces = ["search"];

  connect() {
    useDebounce(this, { wait: 300 });
  }

  search() {
    const query = this.inputTarget.value;

    // --- FIX #3: The Autocomplete Request ---
    // Find the language selector on the page and get its current value
    const languageSelect = document.querySelector(
      '[data-region-selector-target="select"]',
    );
    // Default to 'en-US' if the selector isn't found for some reason
    const language = languageSelect ? languageSelect.value : "en-US";

    if (query.length >= 2) {
      // Add the language parameter to the URL we fetch
      const url = `/movies/autocomplete?query=${encodeURIComponent(query)}&language=${language}`;
      this.resultsTarget.src = url;
      this.resultsTarget.classList.remove("hidden");
    } else {
      this.resultsTarget.classList.add("hidden");
    }
  }

  hide() {
    setTimeout(() => {
      this.resultsTarget.classList.add("hidden");
    }, 150);
  }
}
