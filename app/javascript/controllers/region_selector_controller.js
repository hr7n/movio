import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="region-selector"
export default class extends Controller {
  static targets = ["select", "input", "results"];

  // connect() {
  //   useDebounce(this, { wait: 300 });
  // }

  change() {
    const selectedLanguage = this.selectTarget.value;
    const currentUrl = new URL(window.location.href);
    currentUrl.searchParams.set("language", selectedLanguage);
    // if (!currentUrl.pathname.includes("/search")) {
    //   currentUrl.pathname = "/";
    // }
    window.location.href = currentUrl.toString();
  }
  search() {
    const query = this.inputTarget.value;
    const language = this.selectTarget.value;

    if (query.length >= 2) {
      const url = `/movies/autocomplete?query=${encodeURIComponent(query)}&language=${language}`;
      this.resultsTarget.src = url;
      this.resultsTarget.classList.remove("hidden");
    } else {
      this.resultsTarget.classList.add("hidden");
    }
  }

  hide() {
    setTimeout(() => {
      this.resultTarget.classList.add("hidden");
    }, 150);
  }
}
