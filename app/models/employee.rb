class Employee < ApplicationRecord
  include TimestampTrackable
  include Searchable

  has_many :goals
  has_many :competencies
  has_many :reviews
  belongs_to :department

  def full_name
    "#{first_name} #{last_name}"
  end
end
