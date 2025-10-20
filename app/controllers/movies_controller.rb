class MoviesController < ApplicationController
  before_action :set_api_params, only: [ :index, :search, :autocomplete, :show ]

  before_action :fetch_genres_for_carousel, only: [ :index, :search, :discover ]
  def index
    @pagy = Pagy.new(count: 0, page: 1)

    # always fetch genres for carousel
    @genres = TmdbService.fetch_genres

    # @filter_params = params.permit(:available_on_streaming, :year_from, :year_to, :genre_id)

    # if @filter_params.values.any?(&:present?)
    #   @title = "Filtered Results"
    #   api_data = TmdbService.discover_movies(filters: @filter_params, page: params[:page], language: @language, region: @region)
    #   @movies = api_data["results"] || []
    #   @pagy, @movies = pagy_array(@movies, items: 20)
    # else
    #   @title = "Popular Movies"
    #   @movies = TmdbService.fetch_popular_movies(language: params[:language], region: @region)
    # end
    # check if genre_id is passed in url
    if params[:genre_id].present?
      # find genre name to use as title
      genre = @genres.find { |g| g["id"] == params[:genre_id].to_i }
      @title = genre ? "#{genre["name"]} Movies" : "Movies"

      # fetch movies for specific genre
      @movies = TmdbService.discover_movies_by_genre(genre_id: params[:genre_id], language: @language, region: @region)
    else
      # default homepage
      @title = "Popular Movies"
      @movies = TmdbService.fetch_popular_movies(language: params[:language], region: @region)
    end

    if turbo_frame_request?
      render partial: "homepage_content", locals: { genres: @genres, movies: @movies, title: @title, pagy: @pagy }
    end
    # logic to handle requests for turbo frame
    # if turbo_frame_request?
    #   render partial: "movies_grid", locals: { movies: @movies, title: @title }
    # end
  end

  # form submission
  def search
    search_query = params[:query]
    @title = "Search Results for '#{search_query}'"

    # @filter_params = params.permit(:available_on_streaming, :year_from, :year_to, :genre_id)

    if search_query.present?
      # if @filter_params.values.any?(&:present?)
      #   @title = "Filtered Results for '#{search_query}'"
      #   api_data = TmdbService.discover_movies(filters: @filter_params, page: params[:page], language: @language, region: @region)
      # else
      #   api_data = TmdbService.search_movies(search_query, language: @language, region: @region)
      # end
      # @movies = api_data["results"] || []
      # @pagy, @movies = pagy_array(@movies, items: 20)

      movie_results = TmdbService.search_movies(search_query, language: params[:language], region: @region)
      movies_from_title = movie_results["results"] || []

      movies_from_person = []

      people_results = TmdbService.search_people(search_query, language: @language)
      top_person = people_results["results"]&.first

      if top_person
        person_id = top_person["id"]
        movie_credits = TmdbService.fetch_person_movie_credits(person_id: person_id, language: @language)

        movies_from_person = movie_credits["cast"] || []
      end

      all_movies = (movies_from_title + movies_from_person).uniq { |movie| movie["id"] }

      @movies = all_movies.sort_by { |movie| movie["popularity"] || 0 }.reverse
      # @pagy = Pagy.new(count: @movies.length, page: 1, items: 20)
      @pagy, @movies = pagy_array(@movies, items: 20)
    else
      # empty search form handling
      @movies = []
      @pagy = Pagy.new(count: 0, page: 1)
      flash.now[:notice] = "Please enter a movie title or person's name to search"
    end

    render :index
  end

  def show
    movie_id = params[:id]
    @movie = TmdbService.find_movie_details(movie_id)

    credits = TmdbService.fetch_credits(tmdb_id: movie_id, language: @language)
    @director = credits["crew"]&.find { |member| member["job"] == "Director" }
    @cast = credits["cast"]&.take(6)
    @similar_movies = TmdbService.fetch_similar_movies(tmdb_id: movie_id, language: @langauge)

    watch_provider_data = TmdbService.fetch_watch_providers(tmdb_id: movie_id)
    @streaming_providers = watch_provider_data.dig("results", @region, "flatrate") || []

    if @movie.nil?
      flash[:alert] = "Could not find movie details"
      redirect_to root_path
    end
  end
  def autocomplete
    puts "--- Autocomplete searching for: '#{params[:query]}' ---"
    query = params[:query]
    @movies = []

    if query.present?
      api_data = TmdbService.search_movies(params[:query], language: params[:language])

      @movies = api_data["results"] if api_data
    end

    puts "--- Found #{@movies.count} movies ---"

    render partial: "movies/autocomplete_results", locals: { movies: @movies }
    # api_data = TmdbService.search_movies(params[:query])
    # @movies = api_data["results"] || []

    # render partial: "movies/autocomplete_results", locals: { movies: @movies }
  end

  def set_api_params
    @language = params.fetch(:language, "en-US")

    @region = case @language
    when "en-US" then "US"
    when "es-ES" then "ES"
    when "ja-JP" then "JP"
    when "fr-FR" then "FR"
    else nil
    end
  end

  def fetch_genres_for_carousel
    @genres = TmdbService.fetch_genres
  end

  def discover
    if params[:query].present?
      @title = "Search Results for '#{params[:query]}'"
    elsif params[:genre_id].present?
      genre = @genres.find { |g| g["id"] == params[:genre_id].to_i }
      @title = genre ? "#{genre['name']} Movies" : "Filtered Movies"
    else
      @title = "Filtered Movies"
    end

    @filter_params = params.permit(:query, :available_on_streaming, :year_from, :year_to, :genre_id)

    api_data = TmdbService.unified_movie_search(filters: @filter_params, page: params[:page], language: @language, region: @region)
    @movies = api_data["results"] || []
    @pagy, @movies = pagy_array(@movies, items: 20)

    # The discover action will now handle Turbo Frame requests for the homepage content
    if turbo_frame_request_id == "homepage_content"
      render partial: "homepage_content", locals: { genres: @genres, movies: @movies, title: @title, pagy: @pagy }
    else
      render :index
    end
    # For a full page load, it will render discover.html.erb by default
  end
end
