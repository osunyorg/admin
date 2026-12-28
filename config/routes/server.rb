namespace :server do
  resources :universities do
    collection do
      get :potential
    end
  end
  resources :languages
  resources :tags
  resources :websites do
    collection do
      get :unused
      post :clean_and_rebuild_all_websites
    end
    member do
      post :analyse
      post :clean_and_rebuild
      post :sync_theme_version
      post :unlock_for_background_jobs
      post :update_theme
    end
  end
  resources :extranets, only: [:index, :show]
  resources :blocks, only: [:index, :show]
  resources :optin_users, only: :index
  resources :evolutions
  resources :emergency_messages do
    member do
      post :deliver
    end
  end
  resources :costs
  get 'background-jobs' => 'background_jobs#index', as: :background_jobs
  get 'overrides' => 'overrides#index'
  get 'overrides/show' => 'overrides#show', as: :override
  post 'overrides' => 'overrides#analyse', as: :analyse_overrides
  root to: 'dashboard#index'
end
