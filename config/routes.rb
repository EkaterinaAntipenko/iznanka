Rails.application.routes.draw do
  root "pages#home"

  resources :articles, only: %i[index show], param: :slug

  # /brands/:slug — «Одежда бренда», /brands/:slug/about — «О бренде»
  resources :brands, only: %i[index show], param: :slug do
    get :about, on: :member
  end

  # Калибровка: лента вещей и карточка вещи
  get "calibration", to: "calibration#index", as: :calibration
  get "calibration/:slug", to: "calibration#show", as: :calibration_item

  get "outfits", to: "pages#outfits", as: :outfits
  get "about", to: "pages#about", as: :about
  get "suggest", to: "pages#suggest", as: :suggest
  get "contacts", to: "pages#contacts", as: :contacts
  get "styleguide", to: "pages#styleguide", as: :styleguide

  # API только для чтения — для мини-аппа ВКонтакте (описание в docs/api-v1.md)
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :articles, only: %i[index show], param: :slug
      resources :brands, only: %i[index show], param: :slug
      resources :items, only: %i[index show], param: :slug
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
