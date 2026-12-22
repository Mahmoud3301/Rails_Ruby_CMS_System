class Content < ApplicationRecord
  attr_accessor :image_upload

  belongs_to :language

  belongs_to :original_content,
             class_name: "Content",
             foreign_key: "translated_id",
             optional: true

  has_many :translations,
           class_name: "Content",
           foreign_key: "translated_id",
           dependent: :destroy

  after_destroy_commit :delete_stored_image

  validates :name, presence: true
  validates :language, presence: true

  validates :language_id,
            uniqueness: {
              scope: :translated_id,
              message: "already has a translation in this language."
            },
            if: -> { translated_id.present? }

  scope :originals, -> {
    where(translated_id: nil)
  }

  def self.filtered_by_translation_language(language_id)
    return originals.includes(:language, :translations) if language_id.blank?

    where.not(translated_id: nil)
         .where(language_id: language_id)
         .includes(:language, :original_content)
  end

  def self.dashboard_stats
    {
      total_contents: originals.count,
      total_translations: where.not(translated_id: nil).count
    }
  end

  def self.create_original(attributes)
    new(
      attributes.to_h.except(:image_upload).merge(
        language: Language.arabic
      )
    ).tap do |content|
      content.image_upload = attributes[:image_upload]
    end
  end

  def self.find_with_details(id)
    includes(
      :language,
      { translations: :language },
      original_content: [
        :language,
        { translations: :language }
      ]
    ).find(id)
  end

  def self.find_for_editing(id)
    originals.find(id)
  end

  def self.find_translation_for_editing(id)
    where.not(translated_id: nil)
         .includes(:original_content)
         .find(id)
  end

  def self.available_translation_languages(original_content)
    used_language_ids = original_content.translations.select(:language_id)

    Language.translation_languages
            .where.not(id: used_language_ids)
            .order(:name)
  end

  def self.details_for_display(id, language_id = nil)
    requested_content = find_with_details(id)

    original = requested_content.original_content || requested_content
    arabic = Language.arabic

    available_languages = original.display_languages

    selected_language_id = language_id.presence ||
      (
        requested_content.translated_id.present? ?
          requested_content.language_id : arabic.id
      )

    selected_language = available_languages.find do |language|
      language.id == selected_language_id.to_i
    end || arabic

    {
      content: original,
      available_languages: available_languages,
      selected_language: selected_language,
      display_content: original.content_for_language(selected_language.id),
      translations: original.translations
    }
  end

  def self.translation_form_data(id)
    original = find_for_editing(id)

    {
      content: original,
      available_languages: available_translation_languages(original),
      translation: original.build_translation
    }
  end

  def self.translation_edit_data(id)
    translation = find_translation_for_editing(id)

    {
      translation: translation,
      content: translation.original_content
    }
  end

  def image_owner
    original_content || self
  end

  def display_languages
    translation_languages = translations
      .includes(:language)
      .map(&:language)

    [Language.arabic, *translation_languages]
  end

  def translation_for_language(language_id)
    translations.find_by(language_id: language_id)
  end

  def content_for_language(language_id)
    return self if language_id.to_i == Language.arabic.id

    translation_for_language(language_id) || self
  end

  def build_translation(attributes = {})
    translations.build(attributes)
  end

  def create_translation(attributes)
    translation = build_translation(attributes)
    translation.save

    translation
  end

  def update_translation(attributes)
    update(attributes)
  end

  def save_with_image
    new_image_path = nil

    success = self.class.transaction do
      unless save
        raise ActiveRecord::Rollback
      end

      if image_upload.present?
        new_image_path = ContentImageService.store(image_upload)

        unless update(image_path: new_image_path)
          raise ActiveRecord::Rollback
        end
      end

      true
    end

    unless success
      ContentImageService.delete(new_image_path)
      return false
    end

    true
  rescue ArgumentError => error
    ContentImageService.delete(new_image_path)
    errors.add(:image_upload, error.message)
    false
  end

  def update_with_image(attributes)
    attributes = attributes.to_h.symbolize_keys

    uploaded_file = attributes.delete(:image_upload)
    old_image_path = image_path
    new_image_path = nil

    begin
      new_image_path = ContentImageService.store(uploaded_file) if uploaded_file.present?

      update_attributes = attributes

      if new_image_path.present?
        update_attributes = update_attributes.merge(
          image_path: new_image_path
        )
      end

      unless update(update_attributes)
        ContentImageService.delete(new_image_path)
        return false
      end

      ContentImageService.delete(old_image_path) if new_image_path.present?

      true
    rescue ArgumentError => error
      ContentImageService.delete(new_image_path)
      errors.add(:image_upload, error.message)
      false
    end
  end

  def delete_content
    destroy
  end

  private

  def delete_stored_image
    ContentImageService.delete(image_path)
  end
end