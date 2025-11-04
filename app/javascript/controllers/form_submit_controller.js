import { Controller } from "@hotwired/stimulus";

export default class exteds Controller {
  submit() {
    this.element.querySelector("form".requestSubmit());
  }
}
