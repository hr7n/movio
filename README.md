# mov.io

**mov.io** is a modern, feature-rich movie discovery web application built with Ruby on Rails and Hotwire. It leverages the TMDB API to provide users with a dynamic and seamless experience for searching, filtering, and managing a personal movie watchlist.

The application is designed with a professional, dark-themed UI inspired by industry leaders like Netflix and Letterboxd, focusing on a clean, intuitive, and responsive user experience.

![mov.io Screenshot](public/screenshot1.png)
![mov.io Screenshot](public/screenshot2.png)

---

## Features

*   **Unified Discovery Engine:** A single, powerful interface to find movies.
    *   **Text Search:** Search for movies by title or for people (actors/directors) to see their full filmography.
    *   **Dynamic Genre Filtering:** Browse by genre with a horizontally-scrolling carousel that updates the movie grid instantly without a page reload, using Turbo Frames.
*   **Modern Frontend with Hotwire:**
    *   **Autocomplete Search:** A "typeahead" search bar provides instant suggestions as you type, powered by Stimulus and Turbo Frames.
    *   **Dynamic Watchlist Buttons:** Add or remove movies from your watchlist instantly. The button transforms on the page without any reload, using Turbo Streams.
    *   **Seamless Navigation:** The genre carousel and filtering system update content dynamically, providing a fluid, single-page application feel.
*   **User Accounts & Personalization:**
    *   **Full Authentication:** Secure user sign-up, login, and logout functionality powered by the industry-standard Devise gem.
    *   **Personal Watchlist:** Logged-in users can add movies to a personal watchlist, view their list on a dedicated page, and remove movies.
    *   **Internationalization:** A language/region selector in the navbar biases API results to the user's preference.
*   **Rich Movie Details:**
    *   Comprehensive movie detail pages displaying posters, summary, tagline, budget, revenue, and more.
    *   **Cast & Crew Information:** Automatically fetches and displays the director and top-billed cast for each movie.
    *   **Streaming Providers:** Shows users where a movie is available to stream on popular subscription services in their region.
    *   **Recommendations Carousel:** A horizontally-scrolling list of recommended movies based on user viewing data from the TMDB API.
*   **Performance Optimized:**
    *   **API Caching:** All external API calls to TMDB are cached using the built-in Rails cache, dramatically reducing load times and API usage on subsequent visits.

---

## Tech Stack

*   **Backend:** Ruby on Rails 8.1
*   **Frontend:** Hotwire (Turbo & Stimulus), Tailwind CSS
*   **Database:** SQLite3 (for development)
*   **Authentication:** Devise
*   **Pagination:** Pagy
*   **External APIs:** The Movie Database (TMDB) API
*   **Server:** Puma

---

## Local Setup & Installation

To get a local copy up and running, follow these simple steps.

### Prerequisites

*   Ruby (version specified in `.ruby-version`)
*   Node.js and Yarn
*   Bundler

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/hr7n/movio.git
    cd movio
    ```

2.  **Install Ruby and JavaScript dependencies:**
    ```bash
    bundle install
    yarn install
    ```

3.  **Set up environment variables:**
    This project requires an API key from The Movie Database (TMDB).
    *   Create a file in the root of the project named `.env`:
        ```bash
        touch .env
        ```
    *   Add your TMDB API key to this file:
        ```
        TMDB_API_KEY=your_api_key_goes_here
        ```

4.  **Set up the database:**
    ```bash
    rails db:create
    rails db:migrate
    ```

5.  **Run the development server:**
    This project uses `foreman` to run both the Rails server and the Tailwind CSS watcher process. You must use `bin/dev`.
    ```bash
    bin/dev
    ```

    The application will be available at `http://localhost:3000`.

---

## Future Improvements

*   **Write a comprehensive test suite** using RSpec, FactoryBot, and Capybara.
*   **Expand the data model** to include dedicated pages for Actors and Directors.
*   **Redesign pagination controls** for a more custom, theme-consistent look.
*   **Add user reviews and ratings** for movies.
*   **Advanced Filtering:** Refine results by streaming availability (e.g., "Available on Netflix, Hulu, etc.") and release year range.
