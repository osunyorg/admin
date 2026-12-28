module Favoritable
  extend ActiveSupport::Concern

  included do
    has_many :user_favorites, as: :about, class_name: 'User::Favorite', dependent: :destroy
  end

  def favorite_attachment
    raise NoMethodError, "You must implement favorite_attachment in the including class"
  end
end
