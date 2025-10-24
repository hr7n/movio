class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :watchlists, dependent: :destroy
  has_many :watchlist_movies, through: :watchlists, source: :movie

  def find_watchlist_entry_for(local_movie)
    return nil unless local_movie.persisted?
    watchlists.find_by(movie_id: local_movie.id)
  end
end
