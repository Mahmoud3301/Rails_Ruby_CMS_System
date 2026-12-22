class ContentImagesController < ApplicationController
  def show
    filename = params[:filename]

    unless filename.match?(/\A[0-9a-f-]+\.(jpg|jpeg|png|webp)\z/i)
      return head :not_found
    end

    image_path = Rails.root.join(
      "storage",
      "app",
      "public",
      "contents",
      filename
    )

    return head :not_found unless File.file?(image_path)

    send_file image_path,
              type: Rack::Mime.mime_type(File.extname(filename)),
              disposition: "inline"
  end
end