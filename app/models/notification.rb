class Notification < ApplicationRecord
  belongs_to :user

  enum :severity, %i(info warn success danger)

  validates :title, presence: true
  validates :text, presence: true

  def self.search(q)
    return all if q.blank?
    where("search @@ plainto_tsquery('simple', ?)", q)
  end
end
