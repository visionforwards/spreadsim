Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  resources :orders
  resources :positions do
    collection do
      post :create_by_order
    end
    member do
      post :close_position_by_datetime   
    end
  end
  devise_for :users
  resources :periods
  resources :trading_sessions, only: [:show] do
    member do
      post :update_last_period_date
      post :update_resolution
      post :update_state
    end
  end
  get 'date', to: 'periods#date'
  get 'set-datetime-all', to: 'periods#set_datetime_all'
  get 'close-position', to: 'positions#close', as: 'close_position'

  resources :instruments

  post 'upload', to: 'instruments#upload'

  # The priority is based upon order of creation: first created -> highest priority.
  # See how all your routes lay out with "rake routes".

  # You can have the root of your site routed with "root"
  root 'instruments#index'

  namespace :api do
    namespace :v1 do
      resources :chart_data, only: [] do
        collection do
          get :config, to: 'chart_data#tw_config'
          get :symbols
          get :raw_history_by_count
          get :raw_history
          get :history
        end
      end
    end
  end
end
