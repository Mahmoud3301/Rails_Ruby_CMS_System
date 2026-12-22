class ContentsController < ApplicationController

  def index
    @languages = Language.translation_languages

    @contents = Content.filtered_by_translation_language(
      params[:language_id]
    )
  end

  def new
    @content = Content.new
  end

  def create
    @content = Content.create_original(content_params)

    if @content.save_with_image
      redirect_to contents_path,
                  notice: "Content created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    details = Content.details_for_display(
      params[:id],
      params[:language_id]
    )

    @content = details[:content]
    @available_languages = details[:available_languages]
    @selected_language = details[:selected_language]
    @display_content = details[:display_content]
    @translations = details[:translations]
  end

  def edit
    @content = Content.find_for_editing(params[:id])
  end

  def update
    @content = Content.find_for_editing(params[:id])

    if @content.update_with_image(content_params)
      redirect_to content_path(@content),
                  notice: "Content updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @content = Content.find_for_editing(params[:id])

    if @content.delete_content
      redirect_to contents_path,
                  notice: "Content deleted successfully."
    else
      redirect_to content_path(@content),
                  alert: "Unable to delete content."
    end
  end

  def new_translation
    form_data = Content.translation_form_data(params[:id])

    @content = form_data[:content]
    @available_languages = form_data[:available_languages]
    @translation = form_data[:translation]
  end

  def create_translation
    @content = Content.find_for_editing(params[:id])

    @translation = @content.create_translation(
      translation_params
    )

    if @translation.persisted?
      redirect_to content_path(@content),
                  notice: "Translation created successfully."
    else
      @available_languages =
        Content.available_translation_languages(@content)

      render :new_translation, status: :unprocessable_entity
    end
  end

  def edit_translation
    edit_data = Content.translation_edit_data(params[:id])

    @translation = edit_data[:translation]
    @content = edit_data[:content]
  end

  def update_translation
    edit_data = Content.translation_edit_data(params[:id])

    @translation = edit_data[:translation]
    @content = edit_data[:content]

    if @translation.update_translation(translation_params)
      redirect_to content_path(@content),
                  notice: "Translation updated successfully."
    else
      render :edit_translation, status: :unprocessable_entity
    end
  end

  private

  def content_params
    params.require(:content).permit(
      :name,
      :name_ar,
      :description,
      :description_ar,
      :image_upload
    )
  end

  def translation_params
    params.require(:content).permit(
      :name,
      :name_ar,
      :description,
      :description_ar,
      :language_id
    )
  end
end