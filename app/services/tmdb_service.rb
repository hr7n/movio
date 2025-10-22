require "net/http"
require "json"
require "erb"

class TmdbService
  puts "--- TMDB Service Initializing --- API Key Present? #{!ENV.fetch("TMDB_API_KEY", nil).nil?} ---"

  BASE_URL = "https://api.themoviedb.org/3"
  API_KEY = ENV.fetch("TMDB_API_KEY", nil)

  def self.search_movies(query, page: 1, language: "en-US", region: nil)
    cache_key = [ "search", query, page, language, region ]
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      puts ">>>>>>>>>>>>>>>>>>>>>>>> CACHE MISS: Performing live API search for '#{query}' <<<<<<<<<<<<<<<"

      return { "results" => [], "total_pages" => 0 } if query.blank? || API_KEY.nil?

      encoded_query = ERB::Util.url_encode(query)
      uri_string = "#{BASE_URL}/search/movie?api_key=#{API_KEY}&query=#{encoded_query}&page=#{page}"
      uri_string += "&language=#{language}" if language.present?
      uri_string += "&region=#{region}" if region.present?

      uri = URI(uri_string)
      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        api_data = JSON.parse(response.body)
        if language == "en-US" && api_data["results"]
          api_data["results"].select! { |movie| movie["original_language"] == "en" }
        end
        api_data
      else
        { "results" => [], "total_pages" => 0 }
      end
    end
  end

  def self.fetch_popular_movies(language: "en-US", region: nil)
    cache_key = [ "popular_movies", language, region ]
    Rails.cache.fetch(cache_key, expires_in: 6.hours) do
      puts ">>>>>>>>>>>>>>>>>> CACHE MISS: Performing live API call for POPULAR MOVIES <<<<<<<<<<<<<<"
      return [] if API_KEY.nil?

      uri_string = "#{BASE_URL}/movie/popular?api_key=#{API_KEY}"
      uri_string += "&language=#{language}" if language.present?
      uri_string += "&region=#{region}" if region.present?

      uri = URI(uri_string)
      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)["results"] || []
      else
      []
      end
    end
  end

  def self.find_movie_details(movie_id)
    cache_key = [ "movie_details", movie_id ]
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      puts ">>>>>>>>>>>>>>>>> CACHE MISS: Performing live API all for MOVIE DETAILS ID: #{movie_id} <<<<<<<<<<<<<<<<<<<"
      return nil if movie_id.blank? || API_KEY.nil?
      uri = URI("#{BASE_URL}/movie/#{movie_id}?api_key=#{API_KEY}")
      response = Net::HTTP.get_response(uri)
      JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
    end
  end

  def self.fetch_genres
    cache_key = "movie_genres"
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      puts ">>>>>>>>>>>>> CACHE MISS: Performing live API call for MOVIE GENRES <<<<<<<<<<<<<<"
      uri = URI("#{BASE_URL}/genre/movie/list?api_key=#{API_KEY}")
      response = Net::HTTP.get_response(uri)
      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)["genres"] || []
      else
        []
      end
    end
  end

  def self.discover_movies_by_genre(genre_id:, language: "en-US", region: nil)
    cache_key = [ "discover_by_genre", genre_id, language, region ]
    Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      puts ">>>>>>>>>>> CACHE MISS: Discovering movies for GENRE ID: #{genre_id} <<<<<<<<<<<"
      uri_string = "#{BASE_URL}/discover/movie?api_key=#{API_KEY}&with_genres=#{genre_id}"
      uri_string += "&language=#{language}" if language.present?
      uri_string += "&region=#{region}" if region.present?
      uri = URI(uri_string)
      response=Net::HTTP.get_response(uri)
      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)["results"] || []
      else
        []
      end
    end
  end

  def self.fetch_similar_movies(tmdb_id:, language: "en-US")
    cache_key = [ "similar_movies", tmdb_id, language ]
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      puts ">>>>>>>>>> CACHE MISS: Fetching SIMILAR MOVIES for ID: #{tmdb_id} <<<<<<<<<<<"
      return [] if tmdb_id.blank? || API_KEY.nil?
      # uri string
      uri_string = "#{BASE_URL}/movie/#{tmdb_id}/recommendations?api_key=#{API_KEY}"
      uri_string += "&language=#{language}" if language.present?
      uri = URI(uri_string)
      # handle response
      response = Net::HTTP.get_response(uri)
      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)["results"] || []
      else
        []
      end
    end
  end

  def self.fetch_credits(tmdb_id:, language: "en-US")
    cache_key = [ "movie_credits", tmdb_id, language ]
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      puts ">>>>>>>>>> CACHE MISS: Fetching CREDITS for ID: #{tmdb_id} <<<<<<<<<<<<"
      return {} if tmdb_id.blank? || API_KEY.nil?

      uri_string = "#{BASE_URL}/movie/#{tmdb_id}/credits?api_key=#{API_KEY}&language=#{language}"
      uri = URI(uri_string)

      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body) || {}
      else
        {}
      end
    end
  end

  def self.search_people(query, page: 1, language: "en-US")
    cache_key = [ "search_people", query, page, language ]
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      puts ">>>>>> CACHE MISS: Performing live API search for PERSON '#{query} <<<<<<<<<<"
      return { "results" => [], "total_pages" => 0 } if query.blank? || API_KEY.nil?

      encoded_query = ERB::Util.url_encode(query)

      # build uri for /search/person endpoint
      uri_string = "#{BASE_URL}/search/person?api_key=#{API_KEY}&query=#{encoded_query}&page=#{page}"
      uri_string += "&language=#{language}" if language.present?
      # make api call
      uri = URI(uri_string)
      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
      # return results array
      { "results" => [], "total_pages" => 0 }
      end
    end
  end

  def self.fetch_person_details(person_id:, language: "en-US")
    cache_key = [ "person_details", person_id, language ]
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      puts ">>>>>>>>>> CACHE MISS: Performing live API search for PERSON_DETAILS, ID: #{person_id} <<<<<<<<<"
      return nil if person_id.blank? || API_KEY.nil?

      uri_string = "#{BASE_URL}/person/#{person_id}"
      uri_string += "?api_key=#{API_KEY}&language=#{language}"

      uri = URI(uri_string)
      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
      nil
      end
    end
  end


  def self.fetch_person_movie_credits(person_id:, language: "en-US")
    cache_key = [ "person_movie_credits", person_id, language ]
    Rails.cache.fetch(cache_key, expires_in: 6.hours) do
      puts ">>>>>>> CACHE MISS: Performing live API search for PERSON CREDITS, ID: #{person_id} <<<<<<<"
      return { "cast" => [], "crew" => [] } if person_id.blank? || API_KEY.nil?

      uri_string = "#{BASE_URL}/person/#{person_id}/movie_credits"
      uri_string += "?api_key=#{API_KEY}&language=#{language}"

      uri = URI(uri_string)

      response = Net::HTTP.get_response(uri)
      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
      { "cast" => [], "crew" => [] }
      end
    end
  end

  def self.fetch_watch_providers(tmdb_id:)
    cache_key = [ "watch_providers", tmdb_id ]
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      puts ">>>>>>>>>>> CACHE MISS: Performing live API call for WATCH PROVIDERS, ID: #{tmdb_id} <<<<<<<<<<<<"
      return {} if tmdb_id.blank? || API_KEY.nil?

      uri_string = "#{BASE_URL}/movie/#{tmdb_id}/watch/providers?api_key=#{API_KEY}"
      uri = URI(uri_string)

      response = Net::HTTP.get_response(uri)

      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
      {}
      end
    end
  end

  def self.discover_movies(filters: {}, page: 1, language: "en-US", region: nil)
    cache_key = [ "discover", filters, page, language, region ]
    Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      uri_string = "#{BASE_URL}/discover/movie?api_key=#{API_KEY}&page=#{page}"

      uri_string += "&with_genres=#{filters[:genre_id]}" if filters[:genre_id].present?
      uri_string += "&with_watch_monetization_types=flaterate" if filters[:available_on_streaming] == "1"
      uri_string += "&primary_release_date.gte=#{filters[:year_from]}-01-01" if filters[:year_from].present?
      uri_string += "&primary_release_date.lte=#{filters[:year_to]}-12-31" if filters[:year_to].present?
      uri_string += "&language=#{language}" if language.present?
      uri_string += "&region=#{region}" if region.present?

      response = Net::HTTP.get_response(URI(uri_string))
      if response.is_a?(Net::HTTPSuccess)
        JSON.parse(response.body)
      else
      { "results" => [], "total_pages" => 0 }
      end
    end
  end

  def self.unified_movie_search(filters: {}, page: 1, language: "en-US", region: nil)
    if filters[:query].present?
      query = filters[:query]

      people_results = search_people(query, language: language)
      person_ids = people_results["results"]&.first(3)&.map { |p| p["id"] } || []

      discover_filters = filters.except(:query).merge(with_people: person_ids.join(', '))
      return discover_movies(filters: discover_filters, page: page, language: language, region: region)
    else
      return discover_movies(filters: filters, page: page, language: language, region: region)
    end
  end
end
