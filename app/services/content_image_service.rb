require "fileutils"
require "securerandom"

class ContentImageService
  STORAGE_PATH = Rails.root.join(
    "storage",
    "app",
    "public",
    "contents"
  ).freeze

  ALLOWED_TYPES = {
    "image/jpeg" => ".jpg",
    "image/png" => ".png",
    "image/webp" => ".webp"
  }.freeze

  MAX_FILE_SIZE = 2.megabytes

  # Store uploaded image
  def self.store(uploaded_file)
    return nil unless uploaded_file.present?

    validate!(uploaded_file)

    FileUtils.mkdir_p(STORAGE_PATH)

    extension = ALLOWED_TYPES.fetch(uploaded_file.content_type)
    filename = "#{SecureRandom.uuid}#{extension}"

    full_path = STORAGE_PATH.join(filename)
    relative_path = "contents/#{filename}"

    begin
      uploaded_file.tempfile.rewind

      File.open(full_path, "wb") do |file|
        IO.copy_stream(uploaded_file.tempfile, file)
      end
    rescue StandardError
      File.delete(full_path) if File.exist?(full_path)
      raise
    end

    relative_path
  end

  # Delete stored image
  def self.delete(image_path)
    return if image_path.blank?

    filename = File.basename(image_path)
    full_path = STORAGE_PATH.join(filename)

    File.delete(full_path) if File.file?(full_path)
  end

  # Validate uploaded image
  def self.validate!(uploaded_file)
    unless ALLOWED_TYPES.key?(uploaded_file.content_type)
      raise ArgumentError, "Image must be JPG, PNG, or WebP."
    end

    if uploaded_file.size > MAX_FILE_SIZE
      raise ArgumentError, "Image size must be less than 2 MB."
    end
  end
end