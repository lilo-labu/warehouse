Rails.application.routes.draw do
  devise_for :users
  authenticated :user do
    root "warehouses#index", as: :authenticated_root
  end

  root "pages#home"

  get "offer",    to: "pages#offer"
  get "opening",  to: "pages#opening"

  get "analytics", to: "analytics#index"
  get "reports", to: "reports#index"
  get "reports/export/:type", to: "reports#export", as: :export_report

  resources :audit_logs, only: [:index]
  resources :users, only: [:index, :new, :create, :edit, :update] do
    member do
      patch :block
      patch :unblock
    end
  end

  resources :warehouses do
    resources :storage_zones, except: [:show]
    resources :warehouse_assignments, only: [:index, :create, :destroy]
    resources :inventory_checks, except: [:destroy] do
      member do
        patch :complete
      end
    end
  end

  resources :categories, except: [:show]
  resources :products
  resources :stock_movements, only: [:index, :new, :create]
end
