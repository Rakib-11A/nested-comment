Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }
  resources :posts do
    resources :comments, module: :posts
  end

  resources :comments do
    member do
      get :reply
    end
  end

  root "posts#index"
end
