# app/controllers/watchlists_controller.rb (DEFINITIVE, CORRECTED)
class WatchlistsController < ApplicationController
  before_action :authenticate_user!

  def index
    @movies = current_user.watchlist_movies
  end

  def create
    tmdb_id = params[:movie][:tmdb_id]
    @movie = Movie.find_or_create_by(tmdb_id: tmdb_id) do |movie|
      movie.assign_attributes(movie_params)
    end
    @watchlist_entry = current_user.watchlists.find_or_create_by(movie: @movie)

    # --- THIS IS THE ONLY RESPONSE BLOCK ---
    # It explicitly renders the turbo_stream response and nothing else.
    render turbo_stream: [
      turbo_stream.replace("watchlist-button-#{@movie.tmdb_id}") do
        render_to_string(partial: "watchlists/watchlist_button", locals: { movie: @movie })
      end,
      turbo_stream.replace("watchlist-icon-#{@movie.tmdb_id}") do
        render_to_string(partial: "watchlists/watchlist_icon", locals: { movie: @movie.attributes.merge("id" => @movie.tmdb_id) })
      end
    ], status: :ok # --- FIX: Status must be a symbol (:ok) ---
  end

  def destroy
    @watchlist_entry = current_user.watchlists.find(params[:id])
    @movie = @watchlist_entry.movie
    @watchlist_entry.destroy

    # --- THIS IS THE ONLY RESPONSE BLOCK ---
    render turbo_stream: [
      turbo_stream.remove(@movie),
      turbo_stream.replace("watchlist-button-#{@movie.tmdb_id}") do
        render_to_string(partial: "watchlists/watchlist_button", locals: { movie: @movie })
      end,
      turbo_stream.replace("watchlist-icon-#{@movie.tmdb_id}") do
        # --- FIX: Corrected partial name from 'watchlists_icon' to 'watchlist_icon' ---
        render_to_string(partial: "watchlists/watchlist_icon", locals: { movie: @movie.attributes.merge("id" => @movie.tmdb_id )})
      end
    ], status: :ok # --- FIX: Status must be a symbol (:ok) ---
  end

  private

  def movie_params
    params.require(:movie).permit(:tmdb_id, :title, :poster_path, :release_date)
  end
end
