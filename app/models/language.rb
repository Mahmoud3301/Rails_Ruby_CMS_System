class Language < ApplicationRecord
  ARABIC_LANGUAGE = "Arabic".freeze

  has_many :contents, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  def self.arabic
    find_by!(name: ARABIC_LANGUAGE)
  end

  scope :translation_languages, -> {
    where.not(name: ARABIC_LANGUAGE).order(:name)
  }

  def self.total_count
    count
  end
end