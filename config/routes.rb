Rails.application.routes.draw do

  get "/content_images/:filename",
      to: "content_images#show",
      as: :content_image,
      format: false,
      constraints: {
        filename: /[0-9a-f-]+\.(jpg|jpeg|png|webp)/i
      }

  root "pages#home"

  resources :contents, only: [
    :index,
    :new,
    :create,
    :show,
    :edit,
    :update,
    :destroy
  ] do

    member do
      get :new_translation
      post :create_translation

      get :edit_translation
      patch :update_translation
    end

  end

end