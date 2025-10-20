module ApplicationHelper
  include Pagy::Frontend

  # def on_watchlist?(movie_id)
  #   user_signed_in? && current_user.watchlists.find_by(movie_id: movie_id)
  # end
end
